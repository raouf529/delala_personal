// data/repositories/auth_repository.dart
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/user_model.dart';
import '../../config/api_config.dart';

class AuthRepository {
  final String baseUrl = ApiConfig.baseUrl;
  
  Future<Map<String, dynamic>?> signUp(User user) async {
    try {
      debugPrint(' Attempting to connect to: $baseUrl/auth/register');
      debugPrint(' Request body: ${jsonEncode(user.toRegistrationJson())}');
      
      final response = await http.post(
        Uri.parse('$baseUrl/auth/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(user.toRegistrationJson()),
      ).timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          throw Exception('Connection timeout');
        },
      );

      debugPrint(' Response status: ${response.statusCode}');
      debugPrint(' Response body: ${response.body}');

      if (response.statusCode == 201 || response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        
        // Handle nested response structure from Laravel
        if (responseData['success'] == true && responseData['data'] != null) {
          final data = responseData['data'];
          return {
            'user': User.fromJson(data['user']),
            'token': data['token'],
          };
        }
        
        // Fallback for flat structure
        return {
          'user': User.fromJson(responseData['user']),
          'token': responseData['token'],
        };
      } else {
        debugPrint(' Sign up failed: ${response.body}');
        // Parse error response
        final errorData = jsonDecode(response.body);
        if (errorData['errors'] != null) {
          debugPrint(' Validation errors: ${errorData['errors']}');
        }
        return null;
      }
    } catch (e) {
      debugPrint(' Sign up error: $e');
      return null;
    }
  }

  Future<Map<String, dynamic>?> signIn(String email, String password) async {
    try {
      debugPrint(' Attempting to sign in to: $baseUrl/auth/login');
      
      final response = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'user_email': email,
          'user_password': password,
        }),
      ).timeout(const Duration(seconds: 30));

      debugPrint('Response status: ${response.statusCode}');
      debugPrint('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        
        // Handle nested response structure
        if (responseData['success'] == true && responseData['data'] != null) {
          final data = responseData['data'];
          return {
            'user': User.fromJson(data['user']),
            'token': data['token'],
          };
        }
        
        // Fallback for flat structure
        return {
          'user': User.fromJson(responseData['user']),
          'token': responseData['token'],
        };
      } else {
        debugPrint('Sign in failed: ${response.body}');
        return null;
      }
    } catch (e) {
      debugPrint(' Sign in error: $e');
      return null;
    }
  }

  Future<bool> signOut(String token) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/logout'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );
      return response.statusCode == 200;
    } catch (e) {
      debugPrint('Sign out error: $e');
      return false;
    }
  }

  Future<User?> getCurrentUser(String token) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/auth/user'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        
        // Handle nested response
        if (responseData['success'] == true && responseData['data'] != null) {
          return User.fromJson(responseData['data']);
        }
        
        // Fallback
        return User.fromJson(responseData);
      }
      return null;
    } catch (e) {
      debugPrint('Get current user error: $e');
      return null;
    }
  }
}
