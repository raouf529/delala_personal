import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:project/widgets/navbar.dart';
import 'package:project/widgets/product_card.dart';
import 'package:project/data/models/product_model.dart';
import 'package:project/screens/login.dart';

import '../cubits/wishlist/wishlist_cubit.dart';
import '../cubits/auth/auth_cubit.dart';
import '../src/generated/l10n/app_localizations.dart';

class WishlistPage extends StatefulWidget {
  const WishlistPage({super.key});

  @override
  State<WishlistPage> createState() => _WishlistPageState();
}

class _WishlistPageState extends State<WishlistPage> {
  int? userId;

  @override
  void initState() {
    super.initState();

    userId = context.read<AuthCubit>().currentUserId;

    if (userId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.read<WishlistCubit>().loadFavorites(userId);
      });
    }
  }

  Widget _buildGuestMessage() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.favorite_border, size: 100, color: Colors.grey[400]),
            const SizedBox(height: 24),
            const Text(
              'Login Required',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Please log in to save your favorite items and create your wishlist',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginPage()),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFFC107),
                padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Login to Continue',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFC107),
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios,
            color: Colors.white,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        elevation: 0,
        title: Text(
          AppLocalizations.of(context)!.myWishlist,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w500,
          ),
        ),
        centerTitle: true,
        actions: [
          if (userId != null)
            BlocBuilder<WishlistCubit, Map<String, dynamic>>(
              builder: (context, state) {
                final favorites = state['favorites'] as List? ?? [];

                if (favorites.isEmpty) return const SizedBox.shrink();

                return IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.white),
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (dialogContext) => AlertDialog(
                        title: Text(AppLocalizations.of(context)!.clearWishlist),
                        content: Text(
                          AppLocalizations.of(context)!.clearConfirm,
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(dialogContext),
                            child: Text(AppLocalizations.of(context)!.cancel),
                          ),
                          TextButton(
                            onPressed: () {
                              context
                                  .read<WishlistCubit>()
                                  .clearAllFavorites(userId);
                              Navigator.pop(dialogContext);
                            },
                            child: Text(
                              AppLocalizations.of(context)!.clearAll,
                              style: const TextStyle(color: Colors.red),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
        ],
      ),
      body: userId == null 
        ? _buildGuestMessage()
        : BlocBuilder<WishlistCubit, Map<String, dynamic>>(
            builder: (context, state) {
              final status = state['state'];

              if (status == 'loading') {
                return const Center(
                  child: CircularProgressIndicator(color: Color(0xFFFFC107)),
                );
              }

              if (status == 'error') {
                return _buildError(state['message']);
              }

              if (status == 'done') {
                final favorites = state['favorites'] as List? ?? [];

                if (favorites.isEmpty) {
                  return _buildEmptyWishlist();
                }

                return _buildWishlistItems(favorites);
              }

              return const Center(
                child: CircularProgressIndicator(color: Color(0xFFFFC107)),
              );
            },
          ),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: 1,
        context: context,
        userId: userId,
      ),
    );
  }

  Widget _buildError(String? message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 80, color: Colors.grey[400]),
          const SizedBox(height: 20),
          Text(
            'Something went wrong',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.grey[700],
            ),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              message ?? 'Unable to load wishlist',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[600]),
            ),
          ),
          const SizedBox(height: 30),
          ElevatedButton(
            onPressed: () {
              context.read<WishlistCubit>().loadFavorites(userId);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFFC107),
            ),
            child: const Text(
              'Retry',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyWishlist() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.favorite_border, size: 100, color: Colors.grey[400]),
          const SizedBox(height: 20),
          Text(
            AppLocalizations.of(context)!.wishlistEmpty,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          Text(AppLocalizations.of(context)!.wishlistHint),
        ],
      ),
    );
  }

  Widget _buildWishlistItems(List favorites) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          width: double.infinity,
          color: Colors.white,
          child: Text(
            AppLocalizations.of(context)!.wishlistCount(favorites.length),
            style: const TextStyle(color: Colors.grey),
          ),
        ),
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.55,
            ),
            itemCount: favorites.length,
            itemBuilder: (context, index) {
              final item = favorites[index];
              final product = item['product'] as Product;
              final images = item['images'] as List;

              return ProductCard(
                product: product,
                productImage: images,
                userId: userId,
              );
            },
          ),
        ),
      ],
    );
  }
}
