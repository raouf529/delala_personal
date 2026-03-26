import 'package:flutter/foundation.dart';

import '../models/chat_model.dart';
import '../../services/chat_service.dart';

class ChatRepository {
  final ChatService chatService = ChatService();

  Future<int> insertChat(Chat chat) async {
    try {
      debugPrint('ChatRepository: Creating chat - buyer: ${chat.buyerId}, seller: ${chat.sellerId}');
      
      final response = await chatService.createChat(
        buyerId: chat.buyerId ?? 0,
        sellerId: chat.sellerId ?? 0,
        productId: chat.productId,
      );

      debugPrint('ChatRepository: Response - success: ${response['success']}, message: ${response['message']}');
      
      if (response['success'] == true) {
        debugPrint('ChatRepository: Chat created successfully');
        return 1;
      } else {
        debugPrint('ChatRepository: Failed to create chat - ${response['message']}');
        return 0;
      }
    } catch (e) {
      debugPrint('ChatRepository: Error inserting chat: $e');
      return 0;
    }
  }

  Future<List<Chat>> getChatsByUserId(int userId) async {
    try {
      debugPrint('📋 ChatRepository.getChatsByUserId($userId): Starting...');
      
      final response = await chatService.getChats();
      
      debugPrint('📋 ChatRepository.getChatsByUserId($userId): Got response - ${response['success']}');

      if (response['success'] == true && response['data'] != null) {
        final List<dynamic> chatsList = response['data'];
        debugPrint('📋 ChatRepository.getChatsByUserId($userId): Parsed ${chatsList.length} chats');
        
        final chats = chatsList.map((json) => Chat.fromFirestore(json)).toList();
        debugPrint('📋 ChatRepository.getChatsByUserId($userId): Converted to Chat objects - ${chats.length}');
        
        return chats;
      }
      
      debugPrint('📋 ChatRepository.getChatsByUserId($userId): No data or success is false');
      return [];
    } catch (e) {
      debugPrint('❌ ChatRepository.getChatsByUserId($userId): Error - $e');
      return [];
    }
  }
}

