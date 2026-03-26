// session_manager.dart
import 'package:shared_preferences/shared_preferences.dart';

class SessionManager {
  static const String _keyUserId = 'user_id';
  static const String _keyAuthToken = 'auth_token';

  // Private constructor
  SessionManager._();

  // Singleton instance
  static SessionManager? _instance;
  static SharedPreferences? _prefs;

  // Get instance method
  static Future<SessionManager> getInstance() async {
    if (_instance == null) {
      _instance = SessionManager._();
      _prefs = await SharedPreferences.getInstance();
    }
    return _instance!;
  }

  // Save user ID
  Future<void> saveUserId(int userId) async {
    await _prefs!.setInt(_keyUserId, userId);
  }

  // Get user ID (sync version - deprecated, use getUserIdAsync)
  int? getUserId() {
    return _prefs?.getInt(_keyUserId);
  }

  // Get user ID (async version - recommended)
  Future<int?> getUserIdAsync() async {
    return _prefs?.getInt(_keyUserId);
  }

  // Save auth token
  Future<void> saveAuthToken(String token) async {
    await _prefs!.setString(_keyAuthToken, token);
  }

  // Get auth token
  Future<String?> getAuthToken() async {
    return _prefs?.getString(_keyAuthToken);
  }

  // Get auth token (sync version)
  String? getAuthTokenSync() {
    return _prefs?.getString(_keyAuthToken);
  }

  // Clear user ID only
  Future<void> clearUserId() async {
    await _prefs!.remove(_keyUserId);
  }

  // Clear entire session
  Future<void> clearSession() async {
    await _prefs!.remove(_keyUserId);
    await _prefs!.remove(_keyAuthToken);
  }

  // Check if user is logged in
  Future<bool> isLoggedIn() async {
    final token = _prefs?.getString(_keyAuthToken);
    final userId = _prefs?.getInt(_keyUserId);
    return token != null && userId != null;
  }

  // Check if user is logged in (sync version)
  bool isLoggedInSync() {
    final token = _prefs?.getString(_keyAuthToken);
    final userId = _prefs?.getInt(_keyUserId);
    return token != null && userId != null;
  }
}