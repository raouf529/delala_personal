import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'dart:io';
import 'package:project/data/models/product_model.dart';
import 'package:project/screens/product_details.dart';
import 'package:project/screens/editProduct.dart';
import '../cubits/wishlist/wishlist_cubit.dart';
import '../src/generated/l10n/app_localizations.dart';

class ProductCard extends StatelessWidget {
  final Product product;
  final List<dynamic>? productImage;
  final int? userId;
  final bool isOwnProfile;
  final void Function(String productId)? onDeleteProduct;
  final VoidCallback? onProductUpdated;

  const ProductCard({
    super.key,
    required this.product,
    this.productImage,
    required this.userId,
    this.isOwnProfile = false,
    this.onDeleteProduct,
    this.onProductUpdated,
  });

  bool _isNetworkImage(String path) {
    return path.startsWith('http://') || path.startsWith('https://');
  }

  bool _isAssetImage(String path) {
    return path.startsWith('assets/') || path.startsWith('lib/assets/');
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return BlocBuilder<WishlistCubit, Map<String, dynamic>>(
      builder: (context, state) {
        final favorites = state['favorites'] as List<dynamic>;
        final productId = product.id;
        debugPrint('🔍 ProductCard: product.id=${product.id}, productId=$productId');
        final isFavorite = productId.isNotEmpty && favorites.any(
          (item) => item['productId'] == productId,
        );

        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ProductDetailScreen(product: product),
              ),
            );
          },
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Image Section with Heart Button (only on home)
                Stack(
                  children: [
                    Container(
                      height: 140,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(12),
                          topRight: Radius.circular(12),
                        ),
                      ),
                    ),
                    ClipRRect(
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(12),
                        topRight: Radius.circular(12),
                      ),
                      child: _buildImage(),
                    ),
                    if (!isOwnProfile)
                      Positioned(
                        top: 8,
                        right: 8,
                        child: GestureDetector(
                          onTap: () async {
                            if (userId == null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(loc.pleaseLogInFirst),
                                  duration: const Duration(seconds: 2),
                                ),
                              );
                              return;
                            }

                            final productId = product.id;
                            debugPrint('❤️ Heart tapped: product.id=${product.id}, productId=$productId, userId=$userId');
                            debugPrint('❤️ DEBUG: Full product data: id="${product.id}", startsWith(prod_)=${product.id.startsWith("prod_")}');
                            
                            if (productId.isEmpty) {
                              debugPrint('❌ productId is empty! - product.id=${product.id}');
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Invalid product ID'),
                                  duration: Duration(seconds: 2),
                                ),
                              );
                              return;
                            }

                            final cubit = context.read<WishlistCubit>();

                            if (isFavorite) {
                              showDialog(
                                context: context,
                                builder: (dialogContext) => AlertDialog(
                                  title: const Text('Remove from Wishlist'),
                                  content: const Text('Are you sure you want to remove this item from your wishlist?'),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(dialogContext),
                                      child: const Text('Cancel'),
                                    ),
                                    TextButton(
                                      onPressed: () {
                                        cubit.removeFavorite(userId, productId);
                                        Navigator.pop(dialogContext);
                                      },
                                      child: const Text('Remove', style: TextStyle(color: Colors.red)),
                                    ),
                                  ],
                                ),
                              );
                            } else {
                              await cubit.addFavorite(userId, productId);
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.1),
                                  blurRadius: 4,
                                ),
                              ],
                            ),
                            child: Icon(
                              isFavorite ? Icons.favorite : Icons.favorite_border,
                              size: 18,
                              color: isFavorite ? Colors.red : Colors.grey,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                
                // Content Section (Product Name + Price)
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.productName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'DZD ${product.price.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: Color(0xFFFFC107),
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Edit and Delete Buttons (only on profile)
                if (isOwnProfile)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    child: Column(
                      children: [
                        SizedBox(
                          width: double.infinity,
                          height: 32,
                          child: ElevatedButton.icon(
                            onPressed: () async {
                              final result = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => EditProductPage(product: product),
                                ),
                              );
                              // If edit was successful, trigger reload
                              if (result == true && onProductUpdated != null) {
                                onProductUpdated!();
                              }
                            },
                            icon: const Icon(Icons.edit, size: 14),
                            label: const Text(
                              'Edit',
                              style: TextStyle(fontSize: 12),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFFFC107),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(5),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 3),
                        SizedBox(
                          width: double.infinity,
                          height: 32,
                          child: ElevatedButton.icon(
                            onPressed: () {
                              if (onDeleteProduct != null) {
                                if (product.id.isEmpty) {
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Invalid product ID'),
                                        backgroundColor: Colors.red,
                                        duration: Duration(seconds: 2),
                                      ),
                                    );
                                  }
                                  return;
                                }
                                onDeleteProduct!(product.id);
                              } else {
                                showDialog(
                                  context: context,
                                  builder: (dialogContext) => AlertDialog(
                                    title: const Text('Delete Product'),
                                    content: const Text('Are you sure you want to delete this product? This action cannot be undone.'),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.pop(dialogContext),
                                        child: const Text('Cancel'),
                                      ),
                                      TextButton(
                                        onPressed: () async {
                                          Navigator.pop(dialogContext);
                                          
                                          // Show loading indicator
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            const SnackBar(
                                              content: Text('Deleting product...'),
                                              duration: Duration(seconds: 1),
                                            ),
                                          );

                                          try {
                                            final productRepository = context.read<WishlistCubit>().productRepository;
                                            final success = await productRepository.deleteProduct(product.id);
                                            
                                            if (success && context.mounted) {
                                              ScaffoldMessenger.of(context).showSnackBar(
                                                const SnackBar(
                                                  content: Text('Product deleted successfully'),
                                                  backgroundColor: Colors.green,
                                                  duration: Duration(seconds: 2),
                                                ),
                                              );
                                              // Pop to refresh the profile screen
                                              Navigator.of(context).pop(true);
                                            } else if (context.mounted) {
                                              ScaffoldMessenger.of(context).showSnackBar(
                                                const SnackBar(
                                                  content: Text('Failed to delete product'),
                                                  backgroundColor: Colors.red,
                                                  duration: Duration(seconds: 2),
                                                ),
                                              );
                                            }
                                          } catch (e) {
                                            if (context.mounted) {
                                              ScaffoldMessenger.of(context).showSnackBar(
                                                SnackBar(
                                                  content: Text('Error: $e'),
                                                  backgroundColor: Colors.red,
                                                  duration: const Duration(seconds: 2),
                                                ),
                                              );
                                            }
                                          }
                                        },
                                        child: const Text('Delete', style: TextStyle(color: Colors.red)),
                                      ),
                                    ],
                                  ),
                                );
                              }
                            },
                            icon: const Icon(Icons.delete, size: 14),
                            label: const Text(
                              'Delete',
                              style: TextStyle(fontSize: 12),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red.shade100,
                              foregroundColor: Colors.red,
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(5),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildImage() {
    const imageHeight = 140.0;
    
    if (productImage == null || productImage!.isEmpty) {
      return _buildPlaceholder(imageHeight);
    }

    final path = productImage![0]['imagePath'] as String? ?? '';
    
    if (path.isEmpty) {
      return _buildPlaceholder(imageHeight);
    }

    // Check if it's a network image (URL)
    if (_isNetworkImage(path)) {
      return Image.network(
        path,
        height: imageHeight,
        width: double.infinity,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Container(
            height: imageHeight,
            color: Colors.grey.shade200,
            child: Center(
              child: CircularProgressIndicator(
                value: loadingProgress.expectedTotalBytes != null
                    ? loadingProgress.cumulativeBytesLoaded /
                        loadingProgress.expectedTotalBytes!
                    : null,
              ),
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) {
          debugPrint('Image load error: $error');
          debugPrint('Image path: $path');
          return _buildPlaceholder(imageHeight);
        },
      );
    }
    // Check if it's an asset image
    else if (_isAssetImage(path)) {
      return Image.asset(
        path,
        height: imageHeight,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return _buildPlaceholder(imageHeight);
        },
      );
    }
    // Otherwise treat as file path
    else {
      return Image.file(
        File(path),
        height: imageHeight,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return _buildPlaceholder(imageHeight);
        },
      );
    }
  }

  Widget _buildPlaceholder(double height) {
    return Container(
      height: height,
      color: Colors.grey.shade200,
      child: const Icon(
        Icons.image,
        size: 50,
        color: Colors.grey,
      ),
    );
  }
}

