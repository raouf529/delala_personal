import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import '../../data/repositories/favorite_repository.dart';
import '../../data/models/favorite_model.dart';
import '../../data/repositories/product_repository.dart';
import '../../data/repositories/product_image_repository.dart';
import '../../data/repositories/user_repository.dart';

class WishlistCubit extends Cubit<Map<String, dynamic>> {
  late final FavoriteRepository favoriteRepository;
  late final UserRepository userRepository;
  late final ProductRepository productRepository;
  late final ProductImageRepository productImageRepository;

  WishlistCubit()
      : super({
          'favorites': [],
          'state': 'initial',
          'message': '',
        }) {
    favoriteRepository = GetIt.I<FavoriteRepository>();
    userRepository = GetIt.I<UserRepository>();
    productRepository = GetIt.I<ProductRepository>();
    productImageRepository = GetIt.I<ProductImageRepository>();
  }

  void setAuthToken(String token) {
    debugPrint('📌 WishlistCubit.setAuthToken() called with token=${token.substring(0, 20)}...');
    favoriteRepository.setAuthToken(token);
    debugPrint('✓ WishlistCubit.setAuthToken() completed');
  }

  Future<bool> loadFavorites(int? userId) async {
    debugPrint('📌 WishlistCubit.loadFavorites() called with userId=$userId');
    if (userId == null) {
      debugPrint('✗ userId is null');
      emit({...state, 'state': 'error', 'message': 'Need an account', 'favorites': []});
      return false;
    }

    emit({...state, 'state': 'loading', 'message': '', 'favorites': []});
    
    try {
      debugPrint('→ Fetching favorites from repository...');
      final favorites = await favoriteRepository.getFavoritesByUserId(userId);
      debugPrint('✓ Got ${favorites.length} favorites from repository');
      
      if (favorites.isEmpty) {
        debugPrint('→ No favorites, emitting empty state');
        emit({...state, 'favorites': [], 'state': 'done', 'message': ''});
        return true;
      }

      debugPrint('→ Loading product details for ${favorites.length} favorites...');
      final productsIds = favorites
          .map((favorite) => favorite.productId)
          .where((id) => id != null && id.isNotEmpty)
          .cast<String>()
          .toList();

      // Load products
      final products = await Future.wait(
        productsIds.map((productId) => productRepository.getProductById(productId)),
      );
      debugPrint('✓ Loaded ${products.length} products');

      // Filter out deleted products and format data
      final filteredData = <Map<String, dynamic>>[];
      for (int i = 0; i < products.length; i++) {
        final product = products[i];
        if (product != null && product.status != 'deleted') {
          // Convert product images to the format expected by ProductCard
          final images = product.images.map((imagePath) => {
            'imagePath': imagePath
          }).toList();
          
          filteredData.add({
            'product': product,
            'images': images,
            'userId': favorites[i].userId,
            'productId': favorites[i].productId,
          });
        }
      }
      
      debugPrint('✓ Emitting ${filteredData.length} favorites to UI');

      emit({
        ...state,
        'favorites': filteredData,
        'state': 'done',
        'message': '',
      });
      return true;
    } catch (e) {
      debugPrint('✗ Exception in loadFavorites: $e');
      emit({
        ...state,
        'state': 'error',
        'message': e.toString(),
        'favorites': [],
      });
      return false;
    }
  }

  // Add item to wishlist
  Future<void> addFavorite(int? userId, String? productId) async {
    debugPrint('📌 WishlistCubit.addFavorite() called with userId=$userId, productId=$productId');
    try {
      if (userId == null) {
        debugPrint('✗ userId is null');
        emit({
          ...state,
          'state': 'error',
          'message': 'you need account to add favorite',
        });
        return;
      }
      if (productId == null) {
        debugPrint('✗ productId is null');
        emit({
          ...state,
          'state': 'error',
          'message': ' product is required',
        });
        return;
      }
      
      debugPrint('→ Adding to repository...');
      await favoriteRepository.addFavorite(
        Favorite(
          userId: userId,
          productId: productId)
      );
      debugPrint('→ Reloading favorites...');
      await loadFavorites(userId);
      debugPrint('✓ Favorite added and favorites reloaded');
    } catch (e) {
      debugPrint('✗ Exception in addFavorite: $e');
      emit({
        ...state,
        'state': 'error',
        'message': 'Failed to add item: ${e.toString()}',
      });
    }
  }

  // Remove single item from wishlist
  Future<void> removeFavorite(int? userId, String? productId) async {
    debugPrint('📌 WishlistCubit.removeFavorite() called with userId=$userId, productId=$productId');
    try {
      if (userId == null) {
        debugPrint('✗ userId is null');
        emit({
          ...state,
          'state': 'error',
          'message': 'User ID is required',
        });
        return;
      }

      if (productId == null) {
        debugPrint('✗ productId is null');
        emit({
          ...state,
          'state': 'error',
          'message': ' product is required',
        });
        return;
      }
      
      debugPrint('→ Removing from repository...');
      await favoriteRepository.removeFavorite(userId, productId);
      debugPrint('→ Reloading favorites...');
      await loadFavorites(userId);
      debugPrint('✓ Favorite removed and favorites reloaded');
    } catch (e) {
      debugPrint('✗ Exception in removeFavorite: $e');
      emit({
        ...state,
        'state': 'error',
        'message': 'Failed to remove item: ${e.toString()}',
      });
    }
  }

  // Clear all favorites
  Future<void> clearAllFavorites(int? userId) async {
    try {
      if (userId == null) {
        emit({
          ...state,
          'state': 'error',
          'message': 'User ID is required',
        });
        return;
      }
      
      final favorites = state['favorites'] as List<dynamic>;
      
      if (favorites.isEmpty) {
        return;
      }
      
      await Future.wait(
        favorites.map((item) => 
          favoriteRepository.removeFavorite(
            item['userId'] as int, 
            item['productId'] as String,
          )
        ),
      );
      
      emit({
        ...state,
        'favorites': [],
        'state': 'done',
        'message': '',
      });
    } catch (e) {
      emit({
        ...state,
        'state': 'error',
        'message': 'Failed to clear wishlist: ${e.toString()}',
      });
    }
  }
}

