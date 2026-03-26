import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../../data/repositories/message_repository.dart';
import '../../data/models/message_model.dart';

class MessageCubit extends Cubit<Map<String, dynamic>> {
  late final MessageRepository messageRepository;
  dynamic _currentChatId; // Can be int or String
  int? _currentUserId;
  
  MessageCubit() : super({
    'messages': <Message>[], 
    'state': 'loading', 
    'message': '',
    'lastUpdate': DateTime.now().toIso8601String()
  }) {
    messageRepository = GetIt.I<MessageRepository>();
  }

  Future<bool> loadMessages(dynamic chatId, int? userId) async {
    _currentChatId = chatId;
    _currentUserId = userId;
    
    emit({
      ...state, 
      'state': 'loading', 
      'message': '', 
      'messages': <Message>[]
    });
    
    try {
      List<Message> messages = await messageRepository.getMessagesByChatId(chatId);
      
      // Sort messages by time (oldest first)
      messages.sort((a, b) {
        if (a.sentAt == null || b.sentAt == null) return 0;
        return a.sentAt!.compareTo(b.sentAt!);
      });

      // Mark unread messages as read if they're from the other user
      for (Message message in messages) {
        if (!message.isRead && message.senderId != userId) {
          await messageRepository.markMessageAsRead(
            message.messageId,
            chatId: chatId.toString(),
          );
        }
      }

      // Reload messages to get updated read status
      messages = await messageRepository.getMessagesByChatId(chatId);
      messages.sort((a, b) {
        if (a.sentAt == null || b.sentAt == null) return 0;
        return a.sentAt!.compareTo(b.sentAt!);
      });
      
      emit({
        ...state, 
        'messages': messages, 
        'state': 'done', 
        'message': '',
        'lastUpdate': DateTime.now().toIso8601String()
      });
      return true;
    } catch (e) {
      emit({
        ...state, 
        'state': 'error', 
        'message': 'Failed to load messages: $e', 
        'messages': <Message>[]
      });
      return false;
    }
  }

  Future<bool> sendMessage({
    required dynamic chatId,
    required int? senderId,
    required String text,
    String messageType = 'text',
    String? filePath,
  }) async {
    if (text.trim().isEmpty) {
      emit({
        ...state, 
        'state': 'error', 
        'message': 'Message cannot be empty'
      });
      return false;
    }

    try {
      Message message = Message(
        chatId: chatId,
        senderId: senderId,
        text: text.trim(),
        messageType: messageType,
        sentAt: DateTime.now().toIso8601String(),
        isRead: false,
        filePath: filePath,
      );

      int result = await messageRepository.insertMessage(message);
      
      if (result > 0) {
        // Reload messages from server to get the latest
        await loadMessages(chatId, senderId);
        return true;
      }
      
      emit({
        ...state, 
        'state': 'error', 
        'message': 'Failed to send message'
      });
      return false;
    } catch (e) {
      emit({
        ...state, 
        'state': 'error', 
        'message': 'Failed to send message: $e'
      });
      return false;
    }
  }

  Future<bool> markAsRead(dynamic messageId) async {
    try {
      if (_currentChatId == null) {
        return false;
      }

      await messageRepository.markMessageAsRead(
        messageId,
        chatId: _currentChatId.toString(),
      );
      
      // Update the message in the current list
      final currentMessages = List<Message>.from(state['messages'] as List<Message>);
      final index = currentMessages.indexWhere((msg) => msg.messageId == messageId);
      
      if (index != -1) {
        final message = currentMessages[index];
        currentMessages[index] = Message(
          messageId: message.messageId,
          chatId: message.chatId,
          senderId: message.senderId,
          text: message.text,
          messageType: message.messageType,
          sentAt: message.sentAt,
          isRead: true,
          filePath: message.filePath,
        );
        
        emit({
          ...state, 
          'messages': currentMessages,
          'lastUpdate': DateTime.now().toIso8601String()
        });
      }
      
      return true;
    } catch (e) {
      return false;
    }
  }

  // Add this method to clear messages when leaving chat
  void clearMessages() {
    emit({
      ...state,
      'messages': <Message>[],
      'state': 'loading',
      'message': ''
    });
  }

  // Add this method to refresh messages
  Future<void> refreshMessages() async {
    if (_currentChatId != null && _currentUserId != null) {
      await loadMessages(_currentChatId!, _currentUserId);
    }
  }

  // received message
  void addReceivedMessage(Message message) {
    final currentMessages = List<Message>.from(state['messages'] as List<Message>);
    currentMessages.add(message);
    
    emit({
      ...state,
      'messages': currentMessages,
      'lastUpdate': DateTime.now().toIso8601String()
    });
  }
}