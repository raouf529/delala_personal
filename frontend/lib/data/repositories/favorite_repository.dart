import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/favorite_model.dart';
import '../../screens/session_manager.dart';
import '../../config/api_config.dart';

class FavoriteRepository {
  final String baseUrl = ApiConfig.baseUrl;
  String? _authToken;

  void setAuthToken(String token) {
    _authToken = token;
    debugPrint('✓ FavoriteRepository auth token set: ${token.substring(0, 20)}...');
  }

  Future<String?> _getToken() async {
    if (_authToken != null) {
      return _authToken;
    }
    // Fallback: try to get from session manager
    try {
      final sessionManager = await SessionManager.getInstance();
      final token = await sessionManager.getAuthToken();
      if (token != null) {
        debugPrint('💾 Retrieved token from SessionManager: ${token.substring(0, 20)}...');
        _authToken = token;
      }
      return token;
    } catch (e) {
      debugPrint('Failed to get token from SessionManager: $e');
      return null;
    }
  }

  Future<bool> addFavorite(Favorite favorite) async {
    try {
      // Get token (from memory or session)
      final token = await _getToken();
      
      if (token == null) {
        debugPrint('⚠ No auth token available');
        return false;
      }

      if (favorite.productId == null) {
        debugPrint('⚠ Product ID is null');
        return false;
      }

      final body = jsonEncode({'product_id': favorite.productId});
      debugPrint('→ Sending to backend: $body');
      
      final response = await http.post(
        Uri.parse('$baseUrl/favorites'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: body,
      ).timeout(const Duration(seconds: 10));
      
      debugPrint('← Backend response: ${response.statusCode} - ${response.body}');
      
      if (response.statusCode >= 200 && response.statusCode < 300) {
        debugPrint('✓ Favorite added successfully');
        return true;
      } else {
        debugPrint('⚠ Backend error: ${response.body}');
        return false;
      }
    } catch (e) {
      debugPrint('✗ Error adding favorite: $e');
      return false;
    }
  }

  Future<bool> removeFavorite(int userId, String productId) async {
    try {
      // Get token (from memory or session)
      final token = await _getToken();
      
      if (token == null) {
        debugPrint('⚠ No auth token available');
        return false;
      }

      debugPrint('→ Sending DELETE to backend for productId=$productId');
      final response = await http.delete(
        Uri.parse('$baseUrl/favorites/$productId'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 10));
      
      debugPrint('← Backend response: ${response.statusCode} - ${response.body}');
      
      if (response.statusCode >= 200 && response.statusCode < 300) {
        debugPrint('✓ Favorite removed successfully');
        return true;
      } else {
        debugPrint('⚠ Backend error: ${response.body}');
        return false;
      }
    } catch (e) {
      debugPrint('✗ Error removing favorite: $e');
      return false;
    }
  }

  Future<List<Favorite>> getFavoritesByUserId(int userId) async {
    debugPrint('→ Fetching favorites for userId=$userId from backend...');
    
    final token = await _getToken();
    if (token == null) {
      debugPrint('⚠ No auth token available');
      return [];
    }

    try {
      final response = await http.get(
        Uri.parse('$baseUrl/favorites'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 10));

      debugPrint('← Backend response: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        final List<dynamic> data = jsonData['data'] ?? [];
        debugPrint('✓ Got ${data.length} favorites from backend');
        
        return data
            .map((item) => Favorite(
                  userId: userId,
                  productId: item['product_id']?.toString(),
                ))
            .toList();
      } else {
        debugPrint('⚠ Backend error: ${response.body}');
        return [];
      }
    } catch (e) {
      debugPrint('✗ Backend fetch error for favorites: $e');
      return [];
    }
  }
}

