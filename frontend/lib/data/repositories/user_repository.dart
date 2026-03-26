import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/user_model.dart';
import '/database/dbhelper.dart';
import 'package:sqflite/sqflite.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../config/api_config.dart';

class UserRepository {
  final String baseUrl = ApiConfig.baseUrl; 
  final DBHelper dbHelper = DBHelper.instance;
  
  String? _authToken;

  // Initialize by loading token from SharedPreferences
  Future<void> initialize() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _authToken = prefs.getString('auth_token');
      if (_authToken != null) {
        debugPrint('Auth token loaded from SharedPreferences: ${_authToken!.substring(0, 20)}...');
      } else {
        debugPrint('No auth token found in SharedPreferences');
      }
    } catch (e) {
      debugPrint('Error loading auth token: $e');
    }
  }

  // Set authentication token
  void setAuthToken(String token) {
    _authToken = token;
    debugPrint('Auth token set: ${token.substring(0, 20)}...');
  }

  // Update FCM token
  Future<bool> updateFcmToken(String fcmToken) async {
    try {
      debugPrint('Updating FCM token at: $baseUrl/auth/fcm-token');
      debugPrint('FCM Token: ${fcmToken.substring(0, 20)}...');
      
      final headers = await _getHeadersAsync();
      
      final response = await http.post(
        Uri.parse('$baseUrl/auth/fcm-token'),
        headers: headers,
        body: jsonEncode({'fcm_token': fcmToken}),
      ).timeout(const Duration(seconds: 30));

      debugPrint('Response status: ${response.statusCode}');
      debugPrint('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        if (responseData['success'] == true) {
          debugPrint('FCM token updated successfully');
          return true;
        }
      }
      
      debugPrint('Failed to update FCM token');
      return false;
    } catch (e) {
      debugPrint('Update FCM token error: $e');
      return false;
    }
  }

  // Helper method to get headers with auth token
  Map<String, String> _getHeaders() {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (_authToken != null) 'Authorization': 'Bearer $_authToken',
    };
    debugPrint('Request headers: ${headers.keys.toList()} | Auth included: ${_authToken != null}');
    if (_authToken == null) {
      debugPrint('WARNING: No auth token available for request!');
    }
    return headers;
  }

  // Helper method to ensure token is loaded before making requests
  Future<Map<String, String>> _getHeadersAsync() async {
    if (_authToken == null) {
      await initialize();
    }
    return _getHeaders();
  }

  // Get current user profile
  Future<User?> getCurrentUserProfile() async {
    try {
      debugPrint('Fetching current user profile from: $baseUrl/profile');
      debugPrint('Using auth token: ${_authToken != null ? "YES" : "NO"}');
      
      final headers = await _getHeadersAsync();
      
      final response = await http.get(
        Uri.parse('$baseUrl/profile'),
        headers: headers,
      ).timeout(const Duration(seconds: 30));

      debugPrint('Response status: ${response.statusCode}');
      debugPrint('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        
        if (responseData['success'] == true && responseData['data'] != null) {
          debugPrint('Current user profile fetched successfully');
          return User.fromJson(responseData['data']);
        }
      } else if (response.statusCode == 401) {
        debugPrint('Unauthorized - Token may be invalid or expired');
      }
      return null;
    } catch (e) {
      debugPrint('Get current user profile error: $e');
      return null;
    }
  }

  // Get user by ID with follow status and counts
  Future<Map<String, dynamic>?> getUserById(int userId) async {
    try {
      debugPrint('Fetching user by ID from: $baseUrl/profile/$userId');
      
      final headers = await _getHeadersAsync();
      debugPrint('Using auth token: ${_authToken != null ? "YES (${_authToken!.substring(0, 20)}...)" : "NO"}');
      
      final response = await http.get(
        Uri.parse('$baseUrl/profile/$userId'),
        headers: headers,
      ).timeout(const Duration(seconds: 30));

      debugPrint('Response status: ${response.statusCode}');
      debugPrint('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        
        if (responseData['success'] == true && responseData['data'] != null) {
          final data = responseData['data'];
          
          debugPrint('User data received:');
          debugPrint('   - User ID: ${data['user']['user_id']}');
          debugPrint('   - Is current user: ${data['is_current_user']}');
          debugPrint('   - Is following: ${data['is_following']}');
          debugPrint('   - Followers: ${data['followers_count']}');
          debugPrint('   - Following: ${data['following_count']}');
          
          return {
            'user': User.fromJson(data['user']),
            'is_current_user': data['is_current_user'] ?? false,
            'is_following': data['is_following'] ?? false,
            'followers_count': data['followers_count'] ?? 0,
            'following_count': data['following_count'] ?? 0,
          };
        } else {
          debugPrint('Response success is false or data is null');
        }
      } else if (response.statusCode == 401) {
        debugPrint('Unauthorized - Token may be invalid or expired');
      } else if (response.statusCode == 404) {
        debugPrint('User not found');
      } else {
        debugPrint('Unexpected status code: ${response.statusCode}');
      }
      return null;
    } catch (e) {
      debugPrint('Get user by ID error: $e');
      return null;
    }
  }

  // Update user profile
  Future<User?> updateUser(Map<String, dynamic> userData) async {
    try {
      debugPrint('Updating user profile at: $baseUrl/profile');
      debugPrint('Request body: ${jsonEncode(userData)}');
      
      final headers = await _getHeadersAsync();
      debugPrint('Using auth token: ${_authToken != null ? "YES (${_authToken!.substring(0, 20)}...)" : "NO"}');
      
      final response = await http.put(
        Uri.parse('$baseUrl/profile'),
        headers: headers,
        body: jsonEncode(userData),
      ).timeout(const Duration(seconds: 30));

      debugPrint('Response status: ${response.statusCode}');
      debugPrint('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        
        if (responseData['success'] == true && responseData['data'] != null) {
          debugPrint('User profile updated successfully');
          return User.fromJson(responseData['data']);
        } else {
          debugPrint('Response success=false or data is null');
          debugPrint('   Full response: $responseData');
        }
      } else if (response.statusCode == 401) {
        debugPrint('Unauthorized - Token may be invalid or expired');
        debugPrint('   Response: ${response.body}');
      } else if (response.statusCode == 422) {
        debugPrint('Validation error: ${response.body}');
      } else if (response.statusCode == 404) {
        debugPrint('Route not found - Check if routes are registered properly');
        debugPrint('   URL: $baseUrl/profile');
        debugPrint('   Response: ${response.body}');
      } else {
        debugPrint('Unexpected status: ${response.statusCode}');
        debugPrint('   Response: ${response.body}');
      }
      return null;
    } catch (e, stackTrace) {
      debugPrint('Update user error: $e');
      debugPrint('   Stack trace: $stackTrace');
      return null;
    }
  }

  // Update profile photo
  Future<String?> updateProfilePhoto(String filePath) async {
    try {
      debugPrint('Updating profile photo at: $baseUrl/profile/photo');
      debugPrint('File path: $filePath');
      debugPrint('Using auth token: ${_authToken != null ? "YES (${_authToken!.substring(0, 20)}...)" : "NO"}');
      
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/profile/photo'),
      );
      
      request.headers.addAll({
        'Accept': 'application/json',
        if (_authToken != null) 'Authorization': 'Bearer $_authToken',
      });

      request.files.add(await http.MultipartFile.fromPath('profile_photo', filePath));

      debugPrint('Sending multipart request...');
      final streamedResponse = await request.send().timeout(const Duration(seconds: 60));
      final response = await http.Response.fromStream(streamedResponse);

      debugPrint('Response status: ${response.statusCode}');
      debugPrint('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        
        if (responseData['success'] == true && responseData['data'] != null) {
          debugPrint('Profile photo updated successfully');
          return responseData['data']['profile_photo'];
        } else {
          debugPrint('Response success=false or data is null');
          debugPrint('   Full response: $responseData');
        }
      } else if (response.statusCode == 401) {
        debugPrint('Unauthorized - Token may be invalid or expired');
        debugPrint('   Response: ${response.body}');
      } else if (response.statusCode == 422) {
        debugPrint('Validation error: ${response.body}');
      } else if (response.statusCode == 404) {
        debugPrint('Route not found - Check if routes are registered properly');
        debugPrint('   URL: $baseUrl/profile/photo');
        debugPrint('   Response: ${response.body}');
      } else {
        debugPrint('Unexpected status: ${response.statusCode}');
        debugPrint('   Response: ${response.body}');
      }
      return null;
    } catch (e, stackTrace) {
      debugPrint('Update profile photo error: $e');
      debugPrint('   Stack trace: $stackTrace');
      return null;
    }
  }

  // Follow user
  Future<Map<String, dynamic>?> followUser(int followedId) async {
    try {
      debugPrint('📡 Following user at: $baseUrl/profile/$followedId/follow');
      debugPrint('Using auth token: ${_authToken != null ? "YES" : "NO"}');
      
      final headers = await _getHeadersAsync();
      
      final response = await http.post(
        Uri.parse('$baseUrl/profile/$followedId/follow'),
        headers: headers,
      ).timeout(const Duration(seconds: 30));

      debugPrint('Response status: ${response.statusCode}');
      debugPrint('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        
        if (responseData['success'] == true && responseData['data'] != null) {
          debugPrint('User followed successfully');
          return responseData['data'];
        }
      } else if (response.statusCode == 401) {
        debugPrint('Unauthorized - Token may be invalid or expired');
      } else if (response.statusCode == 400) {
        debugPrint('Bad request: ${response.body}');
      }
      return null;
    } catch (e) {
      debugPrint('Follow user error: $e');
      return null;
    }
  }

  // Unfollow user
  Future<Map<String, dynamic>?> unfollowUser(int followedId) async {
    try {
      debugPrint('Unfollowing user at: $baseUrl/profile/$followedId/follow');
      debugPrint('Using auth token: ${_authToken != null ? "YES" : "NO"}');
      
      final headers = await _getHeadersAsync();
      
      final response = await http.delete(
        Uri.parse('$baseUrl/profile/$followedId/follow'),
        headers: headers,
      ).timeout(const Duration(seconds: 30));

      debugPrint('Response status: ${response.statusCode}');
      debugPrint('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        
        if (responseData['success'] == true && responseData['data'] != null) {
          debugPrint('User unfollowed successfully');
          return responseData['data'];
        }
      } else if (response.statusCode == 401) {
        debugPrint(' Unauthorized - Token may be invalid or expired');
      } else if (response.statusCode == 400) {
        debugPrint('Bad request: ${response.body}');
      }
      return null;
    } catch (e) {
      debugPrint('Unfollow user error: $e');
      return null;
    }
  }

  // Check if following a user
  Future<bool> isFollowing(int userId) async {
    try {
      debugPrint('Checking follow status at: $baseUrl/profile/$userId/is-following');
      debugPrint('Using auth token: ${_authToken != null ? "YES" : "NO"}');
      
      final headers = await _getHeadersAsync();
      
      final response = await http.get(
        Uri.parse('$baseUrl/profile/$userId/is-following'),
        headers: headers,
      ).timeout(const Duration(seconds: 30));

      debugPrint('Response status: ${response.statusCode}');
      debugPrint('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        
        if (responseData['success'] == true && responseData['data'] != null) {
          final isFollowing = responseData['data']['is_following'] ?? false;
          debugPrint('Follow status: $isFollowing');
          return isFollowing;
        }
      } else if (response.statusCode == 401) {
        debugPrint('Unauthorized - Token may be invalid or expired');
      }
      return false;
    } catch (e) {
      debugPrint('Check follow status error: $e');
      return false;
    }
  }

  // Get followers list
  Future<List<User>> getFollowers(int userId) async {
    try {
      debugPrint('Fetching followers from: $baseUrl/profile/$userId/followers');
      debugPrint('Using auth token: ${_authToken != null ? "YES" : "NO"}');
      
      final headers = await _getHeadersAsync();
      
      final response = await http.get(
        Uri.parse('$baseUrl/profile/$userId/followers'),
        headers: headers,
      ).timeout(const Duration(seconds: 30));

      debugPrint('Response status: ${response.statusCode}');
      debugPrint('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        
        if (responseData['success'] == true && responseData['data'] != null) {
          final List<dynamic> data = responseData['data'];
          debugPrint('Fetched ${data.length} followers');
          return data.map((json) => User.fromJson(json)).toList();
        }
      } else if (response.statusCode == 401) {
        debugPrint('Unauthorized - Token may be invalid or expired');
      }
      return [];
    } catch (e) {
      debugPrint('Get followers error: $e');
      return [];
    }
  }

  // Get following list
  Future<List<User>> getFollowing(int userId) async {
    try {
      debugPrint('Fetching following from: $baseUrl/profile/$userId/following');
      debugPrint('Using auth token: ${_authToken != null ? "YES" : "NO"}');
      
      final headers = await _getHeadersAsync();
      
      final response = await http.get(
        Uri.parse('$baseUrl/profile/$userId/following'),
        headers: headers,
      ).timeout(const Duration(seconds: 30));

      debugPrint('Response status: ${response.statusCode}');
      debugPrint('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        
        if (responseData['success'] == true && responseData['data'] != null) {
          final List<dynamic> data = responseData['data'];
          debugPrint('Fetched ${data.length} following');
          return data.map((json) => User.fromJson(json)).toList();
        }
      } else if (response.statusCode == 401) {
        debugPrint('Unauthorized - Token may be invalid or expired');
      }
      return [];
    } catch (e) {
      debugPrint('Get following error: $e');
      return [];
    }
  }

  // Get user products
  Future<List<dynamic>> getUserProducts(int userId) async {
    try {
      debugPrint('Fetching user products from: $baseUrl/profile/$userId/products');
      debugPrint('Using auth token: ${_authToken != null ? "YES" : "NO"}');
      
      final headers = await _getHeadersAsync();
      
      final response = await http.get(
        Uri.parse('$baseUrl/profile/$userId/products'),
        headers: headers,
      ).timeout(const Duration(seconds: 30));

      debugPrint('Response status: ${response.statusCode}');
      debugPrint('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        
        if (responseData['success'] == true && responseData['data'] != null) {
          final products = responseData['data'] as List<dynamic>;
          debugPrint('Fetched ${products.length} products');
          debugPrint('**********$products');
          return products;
        }
      } else if (response.statusCode == 401) {
        debugPrint('Unauthorized - Token may be invalid or expired');
      }
      return [];
    } catch (e) {
      debugPrint('Get user products error: $e');
      return [];
    }
  }

  // ==================== LOCAL DATABASE FALLBACK METHODS ====================
  // These methods use local SQLite database for offline functionality
  
  Future<int> insertUser(User user) async {
    final db = await dbHelper.database;
    return await db.insert('users', user.toJson());
  }

  Future<User?> getUserByEmail(String email) async {
    final db = await dbHelper.database;
    final maps = await db.query('users', where: 'user_email = ?', whereArgs: [email]);
    if (maps.isNotEmpty) return User.fromJson(maps.first);
    return null;
  }

  Future<List<User>> getAllUsers() async {
    final db = await dbHelper.database;
    final result = await db.query('users');
    return result.map((map) => User.fromJson(map)).toList();
  }

  Future<List<User>> getUsersByRole(String role) async {
    final db = await dbHelper.database;
    final result = await db.query('users', where: 'role = ?', whereArgs: [role]);
    return result.map((map) => User.fromJson(map)).toList();
  }

  Future<List<User>> getUsersByCity(int cityId) async {
    final db = await dbHelper.database;
    final result = await db.query('users', where: 'city_id = ?', whereArgs: [cityId]);
    return result.map((map) => User.fromJson(map)).toList();
  }

  Future<int> updateVerificationStatus(int userId, bool isVerified) async {
    final db = await dbHelper.database;
    return await db.update(
      'users',
      {'is_verified': isVerified ? 1 : 0},
      where: 'user_id = ?',
      whereArgs: [userId],
    );
  }

  Future<int> deleteUser(int id) async {
    final db = await dbHelper.database;
    return await db.delete('users', where: 'user_id = ?', whereArgs: [id]);
  }

  Future<int> getFollowersCount(int userId) async {
    final db = await dbHelper.database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM follows WHERE followed_id = ?',
      [userId],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<int> getFollowingCount(int userId) async {
    final db = await dbHelper.database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM follows WHERE follower_id = ?',
      [userId],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }
}
