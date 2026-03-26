import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/api_config.dart';

class ChatService {
  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  /// Get all chats for the current user
  Future<Map<String, dynamic>> getChats() async {
    try {
      final token = await _getToken();
      if (token == null) {
        debugPrint('🔴 ChatService.getChats(): No token found');
        return {
          'success': false,
          'message': 'No authentication token found',
        };
      }

      debugPrint('🔵 ChatService.getChats(): Fetching from ${ApiConfig.chats}');
      debugPrint('🔵 ChatService.getChats(): Token: ${token.substring(0, 20)}...');

      final response = await http.get(
        Uri.parse(ApiConfig.chats),
        headers: ApiConfig.authHeaders(token),
      );

      debugPrint('🟢 ChatService.getChats(): Status: ${response.statusCode}');
      debugPrint('🟢 ChatService.getChats(): Body: ${response.body}');

      final result = jsonDecode(response.body);
      debugPrint('🟢 ChatService.getChats(): Decoded result - success: ${result['success']}, data: ${result['data']}');
      
      return result;
    } catch (e) {
      debugPrint('🔴 ChatService.getChats(): Error - $e');
      return {
        'success': false,
        'message': 'Network error: ${e.toString()}',
      };
    }
  }

  /// Create a new chat
  Future<Map<String, dynamic>> createChat({
    required int buyerId,
    required int sellerId,
    int? productId,
  }) async {
    try {
      final token = await _getToken();
      if (token == null) {
        debugPrint('ChatService: No token found');
        return {
          'success': false,
          'message': 'No authentication token found',
        };
      }

      debugPrint('ChatService: Creating chat - buyer: $buyerId, seller: $sellerId');

      final response = await http.post(
        Uri.parse(ApiConfig.chats),
        headers: ApiConfig.authHeaders(token),
        body: jsonEncode({
          'buyer_id': buyerId,
          'seller_id': sellerId,
          if (productId != null) 'product_id': productId,
        }),
      );

      debugPrint('ChatService: Response status: ${response.statusCode}');
      debugPrint('ChatService: Response body: ${response.body}');

      return jsonDecode(response.body);
    } catch (e) {
      debugPrint('ChatService: Error creating chat - $e');
      return {
        'success': false,
        'message': 'Network error: ${e.toString()}',
      };
    }
  }

  /// Get all messages for a chat
  Future<Map<String, dynamic>> getMessages(String chatId) async {
    try {
      final token = await _getToken();
      if (token == null) {
        return {
          'success': false,
          'message': 'No authentication token found',
        };
      }

      final response = await http.get(
        Uri.parse(ApiConfig.chatMessages(chatId)),
        headers: ApiConfig.authHeaders(token),
      );

      return jsonDecode(response.body);
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: ${e.toString()}',
      };
    }
  }

  /// Send a message
  Future<Map<String, dynamic>> sendMessage({
    required String chatId,
    required String text,
    String messageType = 'text',
  }) async {
    try {
      final token = await _getToken();
      if (token == null) {
        return {
          'success': false,
          'message': 'No authentication token found',
        };
      }

      final response = await http.post(
        Uri.parse(ApiConfig.chatMessages(chatId)),
        headers: ApiConfig.authHeaders(token),
        body: jsonEncode({
          'text': text,
          'message_type': messageType,
        }),
      );

      return jsonDecode(response.body);
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: ${e.toString()}',
      };
    }
  }

  /// Mark a message as read
  Future<Map<String, dynamic>> markMessageAsRead({
    required String chatId,
    required String messageId,
  }) async {
    try {
      final token = await _getToken();
      if (token == null) {
        return {
          'success': false,
          'message': 'No authentication token found',
        };
      }

      final response = await http.patch(
        Uri.parse(ApiConfig.markMessageRead(chatId, messageId)),
        headers: ApiConfig.authHeaders(token),
      );

      return jsonDecode(response.body);
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: ${e.toString()}',
      };
    }
  }

  /// Mark all messages in a chat as read
  Future<Map<String, dynamic>> markAllMessagesAsRead(String chatId) async {
    try {
      final token = await _getToken();
      if (token == null) {
        return {
          'success': false,
          'message': 'No authentication token found',
        };
      }

      final response = await http.post(
        Uri.parse(ApiConfig.markAllMessagesRead(chatId)),
        headers: ApiConfig.authHeaders(token),
      );

      return jsonDecode(response.body);
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: ${e.toString()}',
      };
    }
  }
}

