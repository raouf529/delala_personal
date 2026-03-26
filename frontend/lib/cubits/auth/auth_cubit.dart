// auth_cubit.dart
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:project/data/models/user_model.dart';
import 'package:project/data/repositories/auth_repository.dart';
import 'auth_state.dart';
import '../../screens/session_manager.dart';
import '../../services/notification_service.dart';
import '../wishlist/wishlist_cubit.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthRepository authRepository;
  final SessionManager sessionManager;

  User? _currentUser;
  String? _authToken;

  AuthCubit({required this.authRepository, required this.sessionManager}) 
      : super(AuthInitial()) {
    _loadSession();
  }

  Future<void> _loadSession() async {
  final savedToken = await sessionManager.getAuthToken();
  final savedUserId = sessionManager.getUserId();
  
  if (savedToken != null && savedUserId != null) {
    emit(AuthLoading());
    
    final user = await authRepository.getCurrentUser(savedToken);
    
    if (user != null) {
      _currentUser = user;
      _authToken = savedToken;
      emit(AuthAuthenticated(user: user, token: savedToken));
    } else {
      await sessionManager.clearSession();
      emit(AuthUnauthenticated());
    }
  }
}

  Future<void> signIn(String email, String password) async {
    if (email.isEmpty) {
      emit(AuthUnauthenticated(emailError: "Email is required"));
      return;
    }

    if (password.isEmpty) {
      emit(AuthUnauthenticated(passwordError: "Password is required"));
      return;
    }

    emit(AuthLoading());

    try {
      final result = await authRepository.signIn(email, password);

      if (result != null && result['user'] != null && result['token'] != null) {
        final user = result['user'] as User;
        final token = result['token'] as String;
        
        _currentUser = user;
        _authToken = token;
        
        // Save session
        await sessionManager.saveUserId(user.userId!);
        await sessionManager.saveAuthToken(token);

        await _initializeFCM();
        
        emit(AuthAuthenticated(user: user, token: token));
      } else {
        emit(AuthUnauthenticated(
          generalError: "Invalid email or password",
        ));
      }
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  Future<void> signUp(User user) async {
    // Validate required fields
    if (user.userName.isEmpty) {
      emit(AuthUnauthenticated(generalError: "Name is required"));
      return;
    }
    
    if (user.userEmail.isEmpty) {
      emit(AuthUnauthenticated(emailError: "Email is required"));
      return;
    }
    
    if (user.userPassword == null || user.userPassword!.isEmpty) {
      emit(AuthUnauthenticated(passwordError: "Password is required"));
      return;
    }

    emit(AuthLoading());

    try {
      final result = await authRepository.signUp(user);

      if (result != null && result['user'] != null && result['token'] != null) {
        final newUser = result['user'] as User;
        final token = result['token'] as String;
        
        _currentUser = newUser;
        _authToken = token;
        
        // Save session
        await sessionManager.saveUserId(newUser.userId!);
        await sessionManager.saveAuthToken(token);

        await _initializeFCM();
        
        emit(AuthAuthenticated(user: newUser, token: token));
      } else {
        emit(AuthUnauthenticated(
          generalError: "Signup failed. Try again.",
        ));
      }
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  Future<void> logout() async {
    emit(AuthLoading());
    
    try {
      if (_authToken != null) {
        // Call backend logout endpoint
        await authRepository.signOut(_authToken!);
      }
    } catch (e) {
      // Continue with logout even if API call fails
      debugPrint('Logout API error: $e');
    } finally {
      // Clear local data
      await _cleanupFCM();
      _currentUser = null;
      _authToken = null;
      await sessionManager.clearSession();
      emit(AuthUnauthenticated());
    }
  }

  Future<void> refreshUserData() async {
    if (_authToken != null) {
      try {
        final user = await authRepository.getCurrentUser(_authToken!);
        if (user != null) {
          _currentUser = user;
          emit(AuthAuthenticated(user: user, token: _authToken!));
        }
      } catch (e) {
        debugPrint('Refresh user data error: $e');
      }
    }
  }

    /// Initialize FCM and Wishlist after successful authentication
  Future<void> _initializeFCM() async {
    if (_authToken != null) {
      try {
        debugPrint('_initializeFCM: Starting with token=${_authToken!.substring(0, 20)}...');
        
        // Initialize FCM
        final fcmService = FirebaseMessagingService();
        fcmService.setAuthToken(_authToken!);
        
        final fcmToken = await fcmService.getToken();
        if (fcmToken != null) {
          await fcmService.sendTokenToBackend(fcmToken);
        }

        // Set auth token for wishlist/favorites API calls
        try {
          final wishlistCubit = GetIt.I<WishlistCubit>();
          debugPrint('🔐 Setting token on WishlistCubit...');
          wishlistCubit.setAuthToken(_authToken!);
          debugPrint('✓ Token set on WishlistCubit: ${_authToken!.substring(0, 20)}...');
        } catch (e) {
          debugPrint('✗ Wishlist token set error: $e');
        }
      } catch (e) {
        debugPrint('✗ FCM initialization error: $e');
      }
    } else {
      debugPrint('⚠ _initializeFCM: No auth token available!');
    }
  }

  /// Cleanup FCM on logout
  Future<void> _cleanupFCM() async {
    try {
      await FirebaseMessagingService().deleteToken();
    } catch (e) {
      debugPrint('FCM cleanup error: $e');
    }
  }

  // Getters
  int? get currentUserId => _currentUser?.userId;
  User? get currentUser => _currentUser;
  String? get authToken => _authToken;
  bool get isAuthenticated => state is AuthAuthenticated;
}
