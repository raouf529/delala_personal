import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../../data/repositories/chat_repository.dart';
import '../../data/models/chat_model.dart';

import '../../data/repositories/message_repository.dart';
import '../../data/models/message_model.dart';

import '../../data/repositories/user_repository.dart';
import '../../data/models/user_model.dart';

class ChatCubit extends Cubit<Map<String, dynamic>> {
  late final ChatRepository chatRepo;
  late final MessageRepository messageRepository;
  late final UserRepository userRepo;
  
  ChatCubit() : super({
    'contacts': [], 
    'state': 'loading', 
    'message': '',
    'lastUpdate': DateTime.now().toIso8601String()
  }) {
    chatRepo = GetIt.I<ChatRepository>();
    messageRepository = GetIt.I<MessageRepository>();
    userRepo = GetIt.I<UserRepository>();
  }

  Future<bool> loadChat(int? userId) async {
    if (userId == null) {
      emit({...state, 'state': 'error', 'message': 'Need an account', 'contacts': []});
      return false;
    }

    debugPrint('🚀 ChatCubit.loadChat($userId): Starting...');
    emit({...state, 'state': 'loading', 'message': '', 'contacts': []});
    
    try {
      debugPrint('🚀 ChatCubit.loadChat($userId): Calling repository...');
      List<Chat> chats = await chatRepo.getChatsByUserId(userId);
      
      debugPrint('🚀 ChatCubit.loadChat($userId): Got ${chats.length} chats from repo');
      
      // Filter out chats with null chatId
      chats = chats.where((chat) => chat.chatId != null).toList();
      
      debugPrint('🚀 ChatCubit.loadChat($userId): After filtering nulls: ${chats.length} chats');
      
      if (chats.isEmpty) {
        debugPrint('🚀 ChatCubit.loadChat($userId): No chats, emitting empty state');
        emit({
          ...state, 
          'contacts': [], 
          'state': 'done', 
          'message': '',
          'lastUpdate': DateTime.now().toIso8601String()
        });
        return true;
      }

      // Get all messages for each chat
      debugPrint('🚀 ChatCubit.loadChat($userId): Fetching messages for ${chats.length} chats...');
      final allMessages = await Future.wait(
        chats.map((chat) => messageRepository.getMessagesByChatId(chat.chatId!)),
      );
      debugPrint('🚀 ChatCubit.loadChat($userId): Got messages for all chats');

      // Get the other user in each chat (the contact)
      debugPrint('🚀 ChatCubit.loadChat($userId): Fetching user profiles...');
      final allUsers = await Future.wait(
        chats.map((chat) async {
          // Determine which user is the contact (not the current user)
          int contactId = chat.buyerId == userId ? chat.sellerId! : chat.buyerId!;
          debugPrint('   - Chat ID: ${chat.chatId}, Buyer: ${chat.buyerId}, Seller: ${chat.sellerId}, Contact: $contactId');
          return await userRepo.getUserById(contactId);
        })
      );
      debugPrint('🚀 ChatCubit.loadChat($userId): Got ${allUsers.length} user profiles');

      // Build contacts list with chat info, last message, and user data
      List<Map<String, dynamic>> contacts = [];
      for (int i = 0; i < chats.length; i++) {
        final userDataMap = allUsers[i];
        if (userDataMap != null && userDataMap['user'] != null) {
          final user = userDataMap['user'] as User;
          debugPrint('🚀 ChatCubit.loadChat($userId): Processing contact $i - User: ${user.userName}');
          
          // Sort messages by time to get the last one
          allMessages[i].sort((a, b) {
            if (a.sentAt == null || b.sentAt == null) return 0;
            return b.sentAt!.compareTo(a.sentAt!);
          });
          
          contacts.add({
            'chat': chats[i],
            'contact': user,
            'lastMessage': allMessages[i].isNotEmpty ? allMessages[i].first : null,
            'unreadCount': allMessages[i].where((msg) => !msg.isRead && msg.senderId != userId).length,
          });
          debugPrint('   ✅ Contact added: ${user.userName}');
        } else {
          debugPrint('   ❌ User is null or invalid, skipping');
        }
      }
      
      debugPrint('🚀 ChatCubit.loadChat($userId): Built ${contacts.length} contacts');

      // Sort by most recent message
      contacts.sort((a, b) {
        if (a['lastMessage'] == null && b['lastMessage'] == null) return 0;
        if (a['lastMessage'] == null) return 1;
        if (b['lastMessage'] == null) return -1;
        Message msgA = a['lastMessage'] as Message;
        Message msgB = b['lastMessage'] as Message;
        if (msgA.sentAt == null || msgB.sentAt == null) return 0;
        return msgB.sentAt!.compareTo(msgA.sentAt!);
      });

      emit({
        ...state, 
        'contacts': contacts, 
        'state': 'done', 
        'message': '',
        'lastUpdate': DateTime.now().toIso8601String()
      });
      return true;
    } catch (e) {
      emit({
        ...state, 
        'state': 'error', 
        'message': 'Failed to load chats: $e', 
        'contacts': []
      });
      return false;
    }
  }

  Future<Chat?> createChat(int? userId, int? contactUserId) async {
    if (userId == null || contactUserId == null) {
      emit({...state, 'state': 'error', 'message': 'Invalid user IDs'});
      return null;
    }

    if (userId == contactUserId) {
      emit({...state, 'state': 'error', 'message': 'Cannot create chat with yourself'});
      return null;
    }

    try {
      emit({...state, 'state': 'loading', 'message': 'Creating chat...'});

      // Check if chat already exists between these users
      List<Chat> existingChats = await chatRepo.getChatsByUserId(userId);
      Chat? existingChat;
      
      try {
        existingChat = existingChats.firstWhere(
          (chat) => 
            (chat.buyerId == userId && chat.sellerId == contactUserId) ||
            (chat.buyerId == contactUserId && chat.sellerId == userId),
        );
      } catch (e) {
        existingChat = null;
      }

      if (existingChat != null && existingChat.chatId != null) {
        emit({...state, 'state': 'done', 'message': 'Chat already exists'});
        return existingChat;
      }

      // Create new chat via API
      Chat newChat = Chat(
        buyerId: userId,
        sellerId: contactUserId,
        createdAt: DateTime.now().toIso8601String(),
      );

      int result = await chatRepo.insertChat(newChat);
      
      if (result > 0) {
        // Reload chats to get the newly created chat from server
        await loadChat(userId);
        
        // Find and return the newly created chat
        List<Chat> updatedChats = await chatRepo.getChatsByUserId(userId);
        try {
          Chat? createdChat = updatedChats.firstWhere(
            (chat) => 
              (chat.buyerId == userId && chat.sellerId == contactUserId) ||
              (chat.buyerId == contactUserId && chat.sellerId == userId),
          );
          
          emit({
            ...state, 
            'state': 'done', 
            'message': 'Chat created successfully',
            'lastUpdate': DateTime.now().toIso8601String()
          });
          return createdChat;
        } catch (e) {
          // Fallback if not found
          emit({...state, 'state': 'done', 'message': 'Chat created successfully'});
          return newChat;
        }
      } else {
        emit({...state, 'state': 'error', 'message': 'Failed to create chat'});
        return null;
      }
    } catch (e) {
      emit({...state, 'state': 'error', 'message': 'Error creating chat: $e'});
      return null;
    }
  }

  // refresh chats
  Future<void> refreshChats(int? userId) async {
    if (userId != null) {
      await loadChat(userId);
    }
  }

  // Add this method to get a specific chat
  Chat? getChatByContactId(int contactId) {
    final contacts = state['contacts'] as List<Map<String, dynamic>>;
    for (var contact in contacts) {
      final user = contact['contact'] as User;
      if (user.userId == contactId) {
        return contact['chat'] as Chat;
      }
    }
    return null;
  }
  
}
