// auth_state.dart
import 'package:project/data/models/user_model.dart';

abstract class AuthState {}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class AuthAuthenticated extends AuthState {
  final User user;
  final String token;
  
  AuthAuthenticated({required this.user, required this.token});
}

class AuthUnauthenticated extends AuthState {
  final String? emailError;
  final String? passwordError;
  final String? generalError;

  AuthUnauthenticated({
    this.emailError,
    this.passwordError,
    this.generalError,
  });
}

class AuthError extends AuthState {
  final String message;
  AuthError(this.message);
}