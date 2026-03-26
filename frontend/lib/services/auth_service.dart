import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/api_config.dart';
import '../data/models/user_model.dart';
import '../data/models/api_response.dart';

class AuthService {
  static const String _tokenKey = 'auth_token';
  static const String _userKey = 'user_data';

  // Register new user
  Future<ApiResponse<User>> register(User user) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConfig.register),
        headers: ApiConfig.headers,
        body: jsonEncode(user.toRegistrationJson()),
      );

      final jsonResponse = jsonDecode(response.body);

      if (response.statusCode == 201 && jsonResponse['success'] == true) {
        // Save token and user data
        final token = jsonResponse['data']['token'];
        final user = User.fromJson(jsonResponse['data']['user']);
        
        await _saveToken(token);
        await _saveUser(user);

        return ApiResponse.success(
          message: jsonResponse['message'],
          data: user,
        );
      } else {
        return ApiResponse.error(
          message: jsonResponse['message'] ?? 'Registration failed',
          errors: jsonResponse['errors'],
        );
      }
    } catch (e) {
      return ApiResponse.error(
        message: 'Network error: ${e.toString()}',
      );
    }
  }

  // Login user
  Future<ApiResponse<User>> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConfig.login),
        headers: ApiConfig.headers,
        body: jsonEncode({
          'user_email': email,
          'user_password': password,
        }),
      );

      final jsonResponse = jsonDecode(response.body);

      if (response.statusCode == 200 && jsonResponse['success'] == true) {
        // Save token and user data
        final token = jsonResponse['data']['token'];
        final user = User.fromJson(jsonResponse['data']['user']);
        
        await _saveToken(token);
        await _saveUser(user);

        return ApiResponse.success(
          message: jsonResponse['message'],
          data: user,
        );
      } else {
        return ApiResponse.error(
          message: jsonResponse['message'] ?? 'Login failed',
          errors: jsonResponse['errors'],
        );
      }
    } catch (e) {
      return ApiResponse.error(
        message: 'Network error: ${e.toString()}',
      );
    }
  }

  // Logout user
  Future<ApiResponse<void>> logout() async {
    try {
      final token = await getToken();
      
      if (token != null) {
        await http.post(
          Uri.parse(ApiConfig.logout),
          headers: ApiConfig.authHeaders(token),
        );
      }

      // Clear local data regardless of API response
      await _clearAuthData();

      return ApiResponse.success(message: 'Logged out successfully');
    } catch (e) {
      // Still clear local data even if API call fails
      await _clearAuthData();
      return ApiResponse.success(message: 'Logged out successfully');
    }
  }

  // Get current user from API
  Future<ApiResponse<User>> getCurrentUser() async {
    try {
      final token = await getToken();
      
      if (token == null) {
        return ApiResponse.error(message: 'No token found');
      }

      final response = await http.get(
        Uri.parse(ApiConfig.user),
        headers: ApiConfig.authHeaders(token),
      );

      final jsonResponse = jsonDecode(response.body);

      if (response.statusCode == 200 && jsonResponse['success'] == true) {
        final user = User.fromJson(jsonResponse['data']);
        await _saveUser(user); // Update local cache
        
        return ApiResponse.success(data: user);
      } else {
        return ApiResponse.error(
          message: jsonResponse['message'] ?? 'Failed to get user',
        );
      }
    } catch (e) {
      return ApiResponse.error(
        message: 'Network error: ${e.toString()}',
      );
    }
  }

  // Update user profile
  Future<ApiResponse<User>> updateProfile({
    String? userName,
    String? userPhone,
    String? profilePhoto,
    int? cityId,
  }) async {
    try {
      final token = await getToken();
      
      if (token == null) {
        return ApiResponse.error(message: 'No token found');
      }

      final body = <String, dynamic>{};
      if (userName != null) body['user_name'] = userName;
      if (userPhone != null) body['user_phone'] = userPhone;
      if (profilePhoto != null) body['profile_photo'] = profilePhoto;
      if (cityId != null) body['city_id'] = cityId;

      final response = await http.put(
        Uri.parse(ApiConfig.updateProfile),
        headers: ApiConfig.authHeaders(token),
        body: jsonEncode(body),
      );

      final jsonResponse = jsonDecode(response.body);

      if (response.statusCode == 200 && jsonResponse['success'] == true) {
        final user = User.fromJson(jsonResponse['data']);
        await _saveUser(user); // Update local cache
        
        return ApiResponse.success(
          message: jsonResponse['message'],
          data: user,
        );
      } else {
        return ApiResponse.error(
          message: jsonResponse['message'] ?? 'Update failed',
        );
      }
    } catch (e) {
      return ApiResponse.error(
        message: 'Network error: ${e.toString()}',
      );
    }
  }

  // Check if user is logged in
  Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null;
  }

  // Get saved token
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  // Get saved user
  Future<User?> getSavedUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString(_userKey);
    
    if (userJson != null) {
      return User.fromJson(jsonDecode(userJson));
    }
    return null;
  }

  // Private: Save token
  Future<void> _saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  // Private: Save user
  Future<void> _saveUser(User user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userKey, jsonEncode(user.toJson()));
  }

  // Private: Clear auth data
  Future<void> _clearAuthData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userKey);
  }
}