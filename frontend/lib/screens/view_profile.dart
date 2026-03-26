/*import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tabler_icons/tabler_icons.dart';

import 'package:project/data/models/user_model.dart';
import 'package:project/data/models/product_model.dart';
import 'package:project/data/repositories/product_repository.dart';
import 'package:project/data/repositories/product_image_repository.dart';
import 'package:project/data/repositories/user_repository.dart';

import 'package:project/cubits/chat/chat_cubit.dart';
import 'package:project/cubits/auth/auth_cubit.dart';
import 'package:project/cubits/profile/profile_cubit.dart'; // Import Profile Cubit
import 'package:project/cubits/profile/profile_states.dart'; // Import Profile State
import 'package:project/cubits/home_cubit.dart'; // Needed for ProfileCubit constructor

import 'package:project/screens/messages.dart';
import 'package:project/screens/product_details.dart';
import '../src/generated/l10n/app_localizations.dart';

class ViewProfilePage extends StatelessWidget {
  final int userId; // The user whose profile we're viewing

  const ViewProfilePage({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    // 1. Initialize a specific Cubit for this view
    // We pass the global HomeCubit just to satisfy the constructor, though we won't delete products here.
    return BlocProvider(
      create: (context) => ProfileCubit(
        userRepository: UserRepository(),
        homeCubit: context.read<HomeCubit>(),
        productRepository: ProductRepository(),
      )..loadProfile(userId, context.read<AuthCubit>().currentUserId),
      child: const _ViewProfileView(),
    );
  }
}

class _ViewProfileView extends StatefulWidget {
  const _ViewProfileView();

  @override
  State<_ViewProfileView> createState() => _ViewProfileViewState();
}

class _ViewProfileViewState extends State<_ViewProfileView> {
  final ProductRepository _productRepository = ProductRepository();
  final ProductImageRepository _productImageRepository =
      ProductImageRepository();

  List<Product> _displayProducts = [];

  @override
  void initState() {
    super.initState();
    // We load the products manually here to keep the image logic consistent with your other screens
    _fetchUserProducts();
  }

  Future<void> _fetchUserProducts() async {
    try {
      // Get the userId from the Cubit state (once loaded) or the parent widget context if accessible.
      // Since we are inside the builder, we wait for the state to give us the user ID,
      // or we can grab it from the context if we refactored slightly.
      // For now, let's access the User ID from the ProfileCubit state listener or logic below.
      // However, a cleaner way in initState is tricky without the ID passed down.
      // Let's rely on the BlocBuilder to give us the User ID, then fetch products.
    } catch (e) {
      debugdebugPrint("Error loading user products: $e");
    }
  }

  // Helper to fetch products once we know the ID
  Future<void> _loadProductsForUser(int userId) async {
    final products = await _productRepository.getProductsBySellerId(userId);
    final productsWithImages = <Product>[];

    for (final product in products) {
      if (product.productId != null) {
        final imageRecords = await _productImageRepository.getImagesByProductId(
          product.productId!,
        );
        final List<String> productImages = imageRecords
            .map((img) => img.imagePath)
            .toList();

        productsWithImages.add(
          Product(
            productId: product.productId,
            sellerId: product.sellerId,
            categoryId: product.categoryId,
            locationId: product.locationId,
            productName: product.productName,
            description: product.description,
            price: product.price,
            condition: product.condition,
            status: product.status,
            quantity: product.quantity,
            createdAt: product.createdAt,
            updatedAt: product.updatedAt,
            images: productImages,
          ),
        );
      }
    }

    if (mounted) {
      setState(() {
        _displayProducts = productsWithImages;
      });
    }
  }

  Future<void> _startChat(User targetUser) async {
    final currentUserId = context.read<AuthCubit>().currentUserId;

    if (currentUserId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please log in to send messages')),
      );
      return;
    }

    if (targetUser.userId == currentUserId) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You cannot message yourself')),
      );
      return;
    }

    // Show loading
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(color: Color(0xFFFFC107)),
      ),
    );

    try {
      final chatCubit = context.read<ChatCubit>();
      // Use targetUser.userId safely
      final chat = await chatCubit.createChat(
        currentUserId,
        targetUser.userId!,
      );

      Navigator.of(context).pop(); // Close loading

      if (chat != null && chat.chatId != null) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ChatDetailPage(
              chatId: chat.chatId!,
              userId: currentUserId,
              otherUserId: targetUser.userId!,
              otherUserName: targetUser.userName,
              otherUserAvatar: targetUser.profilePhoto ?? '',
            ),
          ),
        );
      }
    } catch (e) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(253, 253, 253, 253),
      // 2. Use BlocConsumer to listen to state changes
      body: BlocConsumer<ProfileCubit, ProfileState>(
        listener: (context, state) {
          if (state is ProfileLoaded && _displayProducts.isEmpty) {
            // Load products only once when user data is ready
            _loadProductsForUser(state.user.userId!);
          }
        },
        builder: (context, state) {
          if (state is ProfileLoading) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFFFFC107)),
            );
          }

          if (state is ProfileError) {
            return Center(child: Text(state.message));
          }

          if (state is ProfileLoaded) {
            final user = state.user;
            final isFollowing = state.isFollowing;
            final followers = state.followersCount;
            final following = state.followingCount;

            return SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 100),
                child: Column(
                  children: [
                    // --- HEADER ---
                    Container(
                      decoration: const BoxDecoration(
                        color: Color(0xFFFFC107),
                        borderRadius: BorderRadius.only(
                          bottomLeft: Radius.circular(30),
                          bottomRight: Radius.circular(30),
                        ),
                      ),
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              IconButton(
                                icon: const Icon(
                                  Icons.arrow_back_ios,
                                  color: Colors.white,
                                  size: 20,
                                ),
                                onPressed: () => Navigator.pop(context),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                AppLocalizations.of(context)!.back,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    // --- PROFILE CARD ---
                    Transform.translate(
                      offset: const Offset(0, -90),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(15),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.1),
                                blurRadius: 20,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            children: [
                              // Avatar
                              Transform.translate(
                                offset: const Offset(0, -70),
                                child: Container(
                                  width: 130,
                                  height: 130,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 5,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(alpha: 0.15),
                                        blurRadius: 15,
                                        offset: const Offset(0, 5),
                                      ),
                                    ],
                                  ),
                                  child: ClipOval(child: _buildAvatar(user)),
                                ),
                              ),

                              // Info
                              Transform.translate(
                                offset: const Offset(0, -40),
                                child: Column(
                                  children: [
                                    Text(
                                      user.userName,
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black87,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    if (user.userEmail.isNotEmpty)
                                      _buildContactItem(
                                        TablerIcons.mail,
                                        user.userEmail,
                                      ),
                                    if (user.userPhone != null &&
                                        user.userPhone!.isNotEmpty)
                                      _buildContactItem(
                                        TablerIcons.phone,
                                        user.userPhone!,
                                      ),
                                    if (user.cityId != null)
                                      _buildContactItem(
                                        TablerIcons.map_pin,
                                        '${AppLocalizations.of(context)!.location} ${user.cityId} • Algeria',
                                      ),
                                  ],
                                ),
                              ),

                              // Stats (REAL DATA)
                              Transform.translate(
                                offset: const Offset(0, -20),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceEvenly,
                                  children: [
                                    _buildStatItem(
                                      _displayProducts.length.toString(),
                                      AppLocalizations.of(
                                        context,
                                      )!.publications,
                                    ),
                                    Container(
                                      width: 1,
                                      height: 40,
                                      color: Colors.grey[300],
                                    ),
                                    _buildStatItem(
                                      followers.toString(),
                                      AppLocalizations.of(context)!.followers,
                                    ), // Real Count
                                    Container(
                                      width: 1,
                                      height: 40,
                                      color: Colors.grey[300],
                                    ),
                                    _buildStatItem(
                                      following.toString(),
                                      AppLocalizations.of(context)!.following,
                                    ), // Real Count
                                  ],
                                ),
                              ),

                              const SizedBox(height: 10),

                              // Action Buttons
                              Row(
                                children: [
                                  // --- FOLLOW BUTTON ---
                                  Expanded(
                                    child: ElevatedButton(
                                      onPressed: () {
                                        final currentUserId = context
                                            .read<AuthCubit>()
                                            .currentUserId;
                                        if (currentUserId != null) {
                                          // 3. Trigger Follow Logic
                                          context
                                              .read<ProfileCubit>()
                                              .toggleFollow(
                                                currentUserId,
                                                user.userId!,
                                              );
                                        } else {
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            const SnackBar(
                                              content: Text(
                                                'Please log in to follow',
                                              ),
                                            ),
                                          );
                                        }
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: isFollowing
                                            ? Colors.grey
                                            : const Color(
                                                0xFFFFC107,
                                              ), // Grey if following
                                        foregroundColor: Colors.white,
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 14,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            15,
                                          ),
                                        ),
                                        elevation: 0,
                                      ),
                                      child: Text(
                                        isFollowing
                                            ? 'Unfollow'
                                            : AppLocalizations.of(
                                                context,
                                              )!.follow, // Change Text
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  // --- MESSAGE BUTTON ---
                                  Expanded(
                                    child: OutlinedButton(
                                      onPressed: () => _startChat(user),
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: const Color(
                                          0xFFFFC107,
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 14,
                                        ),
                                        side: const BorderSide(
                                          color: Color(0xFFFFC107),
                                          width: 2,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            15,
                                          ),
                                        ),
                                      ),
                                      child: Text(
                                        AppLocalizations.of(context)!.message,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    // --- PRODUCTS ---
                    if (_displayProducts.isNotEmpty)
                      Transform.translate(
                        offset: const Offset(0, -50),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    AppLocalizations.of(context)!.publications,
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black87,
                                    ),
                                  ),
                                  Text(
                                    '${_displayProducts.length} ${AppLocalizations.of(context)!.publications}',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              GridView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                gridDelegate:
                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: 2,
                                      crossAxisSpacing: 12,
                                      mainAxisSpacing: 12,
                                      childAspectRatio: 0.68,
                                    ),
                                itemCount: _displayProducts.length,
                                itemBuilder: (context, index) {
                                  final product = _displayProducts[index];
                                  return _buildProductCard(product);
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            );
          }
          return const SizedBox(); // Fallback
        },
      ),
    );
  }

  // --- Helpers ---

  Widget _buildAvatar(User user) {
    if (user.profilePhoto != null && user.profilePhoto!.isNotEmpty) {
      if (user.profilePhoto!.startsWith('http')) {
        return Image.network(
          user.profilePhoto!,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _buildDefaultAvatar(user),
        );
      } else {
        return Image.file(
          File(user.profilePhoto!),
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _buildDefaultAvatar(user),
        );
      }
    }
    return _buildDefaultAvatar(user);
  }

  Widget _buildDefaultAvatar(User user) {
    return Container(
      color: const Color(0xFFB3E5FC),
      child: Center(
        child: Text(
          user.userName.isNotEmpty ? user.userName[0].toUpperCase() : 'U',
          style: const TextStyle(
            fontSize: 50,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  Widget _buildProductCard(Product product) {
    final imagePath = product.images.isNotEmpty ? product.images[0] : null;

    Widget buildSmartImage(String path) {
      // Network image
      if (path.startsWith('http')) {
        return Image.network(
          path,
          height: 120,
          width: double.infinity,
          fit: BoxFit.cover,
        );
      }

      // Asset image
      if (path.startsWith('lib/assets/')) {
        return Image.asset(
          path,
          height: 120,
          width: double.infinity,
          fit: BoxFit.cover,
        );
      }

      // Local file image
      return Image.file(
        File(path),
        height: 120,
        width: double.infinity,
        fit: BoxFit.cover,
      );
    }

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ProductDetailScreen(product: product),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
              child: imagePath != null
                  ? buildSmartImage(imagePath)
                  : Container(
                      height: 120,
                      color: Colors.grey[300],
                      child: const Icon(Icons.image),
                    ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.productName,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '\$${product.price.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFFFC107),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContactItem(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 16, color: Colors.grey[600]),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              text,
              style: TextStyle(fontSize: 14, color: Colors.grey[700]),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(fontSize: 14, color: Colors.grey[600])),
      ],
    );
  }
}
*/

