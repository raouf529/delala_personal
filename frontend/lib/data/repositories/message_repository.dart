import 'package:flutter/foundation.dart';

import '../models/message_model.dart';
import '../../services/chat_service.dart';

class MessageRepository {
  final ChatService chatService = ChatService();

  Future<int> insertMessage(Message message) async {
    try {
      // Send message via API
      final response = await chatService.sendMessage(
        chatId: message.chatId.toString(),
        text: message.text ?? '',
        messageType: message.messageType ?? 'text',
      );

      if (response['success'] == true && response['data'] != null) {
        // Return a success indicator (we don't use int IDs anymore, but keep compatibility)
        return 1;
      }
      return 0;
    } catch (e) {
      debugPrint('Error inserting message: $e');
      return 0;
    }
  }

  Future<List<Message>> getMessagesByChatId(dynamic chatId) async {
    try {
      final response = await chatService.getMessages(chatId.toString());

      if (response['success'] == true && response['data'] != null) {
        final List<dynamic> messagesList = response['data'];
        return messagesList.map((json) => Message.fromFirestore(json)).toList();
      }
      return [];
    } catch (e) {
      debugPrint('Error getting messages: $e');
      return [];
    }
  }

  Future<int> markMessageAsRead(dynamic messageId, {String? chatId}) async {
    try {
      if (chatId == null) {
        debugPrint('Chat ID is required to mark message as read');
        return 0;
      }

      final response = await chatService.markMessageAsRead(
        chatId: chatId,
        messageId: messageId.toString(),
      );

      return response['success'] == true ? 1 : 0;
    } catch (e) {
      debugPrint('Error marking message as read: $e');
      return 0;
    }
  }

  Future<int> markAllMessagesAsRead(dynamic chatId) async {
    try {
      final response = await chatService.markAllMessagesAsRead(chatId.toString());
      return response['success'] == true ? 1 : 0;
    } catch (e) {
      debugPrint('Error marking all messages as read: $e');
      return 0;
    }
  }
}

