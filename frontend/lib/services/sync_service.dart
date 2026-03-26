// services/sync_service.dart
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:project/services/connectivity_service.dart';
import 'package:project/data/repositories/product_repository.dart';
import 'package:project/data/repositories/category_repository.dart';
import 'package:project/data/repositories/user_repository.dart';
import 'package:project/data/repositories/favorite_repository.dart';
import 'package:project/data/repositories/chat_repository.dart';
import 'package:project/data/repositories/message_repository.dart';

class SyncService {
  final ConnectivityService connectivityService;
  final ProductRepository productRepository;
  final CategoryRepository categoryRepository;
  final UserRepository userRepository;
  final FavoriteRepository favoriteRepository;
  final ChatRepository chatRepository;
  final MessageRepository messageRepository;

  Timer? _syncTimer;
  bool _isSyncing = false;

  SyncService({
    required this.connectivityService,
    required this.productRepository,
    required this.categoryRepository,
    required this.userRepository,
    required this.favoriteRepository,
    required this.chatRepository,
    required this.messageRepository,
  });

  Future<void> initialize() async {
    // Listen to connectivity changes
    connectivityService.onConnectivityChanged.listen((isConnected) {
      if (isConnected) {
        syncAll();
      }
    });

    // Schedule periodic sync every 5 minutes
    _syncTimer = Timer.periodic(const Duration(minutes: 5), (timer) {
      syncAll();
    });

    // Initial sync if connected
    final isConnected = await connectivityService.isConnected();
    if (isConnected) {
      syncAll();
    }
  }

  Future<void> syncAll() async {
    if (_isSyncing) return;
    
    final isConnected = await connectivityService.isConnected();
    if (!isConnected) return;

    _isSyncing = true;
    
    try {
      debugPrint(' Starting sync...');
      
      // Sync in order of dependencies
      await _syncCategories();
      await _syncProducts();
      await _syncUsers();
      await _syncFavorites();
      await _syncChats();
      await _syncMessages();
      
      debugPrint(' Sync completed successfully');
    } catch (e) {
      debugPrint(' Sync error: $e');
    } finally {
      _isSyncing = false;
    }
  }

  Future<void> _syncCategories() async {
    // TODO: Implement API calls to fetch and sync categories
    debugPrint('Syncing categories...');
  }

  Future<void> _syncProducts() async {
    // TODO: Implement API calls to fetch and sync products
    debugPrint('Syncing products...');
  }

  Future<void> _syncUsers() async {
    // TODO: Implement API calls to fetch and sync users
    debugPrint('Syncing users...');
  }

  Future<void> _syncFavorites() async {
    // TODO: Implement API calls to fetch and sync favorites
    debugPrint('Syncing favorites...');
  }

  Future<void> _syncChats() async {
    // TODO: Implement API calls to fetch and sync chats
    debugPrint('Syncing chats...');
  }

  Future<void> _syncMessages() async {
    // TODO: Implement API calls to fetch and sync messages
    debugPrint('Syncing messages...');
  }

  // Manual sync trigger
  Future<void> forceSyncAll() async {
    await syncAll();
  }

  void dispose() {
    _syncTimer?.cancel();
  }
}
