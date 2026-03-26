import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:project/data/models/product_model.dart';
import 'package:project/data/repositories/user_repository.dart';
import 'package:project/cubits/wishlist/wishlist_cubit.dart';
import 'package:project/cubits/chat/chat_cubit.dart';
import 'package:project/cubits/auth/auth_cubit.dart';
import 'package:project/screens/messages.dart';

class ProductDetailScreen extends StatefulWidget {
  final Product product;

  const ProductDetailScreen({super.key, required this.product});

  @override
  _ProductDetailScreenState createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  List<String> _productImages = [];
  int selectedImageIndex = 0;
  String? sellerName;
  String? sellerAvatar;
  String? currentStatus;

  @override
  void initState() {
    super.initState();
    _productImages = widget.product.images;
    currentStatus = widget.product.status;
    _loadSellerInfo();

    final userId = context.read<AuthCubit>().currentUserId;
    if (userId != null) {
      context.read<WishlistCubit>().loadFavorites(userId);
    }
  }

  Future<void> _loadSellerInfo() async {
    if (widget.product.ownerId.isNotEmpty) {
      try {
        final userRepo = UserRepository();
        final sellerId = int.tryParse(widget.product.ownerId);
        if (sellerId == null) return;

        final seller = await userRepo.getUserById(sellerId);
        if (seller != null && mounted) {
          setState(() {
            sellerName = seller['userName'] as String?;
            sellerAvatar = seller['profilePhoto'] as String?;
          });
        }
      } catch (e) {
        debugPrint('Error loading seller info: $e');
      }
    }
  }

  Future<void> _updateProductStatus(String newStatus) async {
    try {
      // Backend update not wired here yet.

      if (mounted) {
        setState(() {
          currentStatus = newStatus;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Status updated to $newStatus'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update status: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }

  void _showStatusDialog() {
    final statuses = ['active', 'sold', 'reserved', 'deleted'];

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Update Product Status'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: statuses.map((status) {
              return ListTile(
                leading: Icon(
                  _getStatusIcon(status),
                  color: _getStatusColor(status),
                ),
                title: Text(
                  status.toUpperCase(),
                  style: TextStyle(
                    fontWeight: currentStatus == status
                        ? FontWeight.bold
                        : FontWeight.normal,
                    color: currentStatus == status
                        ? const Color(0xFFFFC107)
                        : Colors.black87,
                  ),
                ),
                trailing: currentStatus == status
                    ? const Icon(Icons.check, color: Color(0xFFFFC107))
                    : null,
                onTap: () {
                  Navigator.pop(context);
                  if (currentStatus != status) {
                    _updateProductStatus(status);
                  }
                },
              );
            }).toList(),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Cancel',
                style: TextStyle(color: Color(0xFFFFC107)),
              ),
            ),
          ],
        );
      },
    );
  }

  IconData _getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'active':
        return Icons.check_circle;
      case 'sold':
        return Icons.shopping_bag;
      case 'reserved':
        return Icons.bookmark;
      case 'deleted':
        return Icons.delete;
      default:
        return Icons.help;
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'active':
        return Colors.green;
      case 'sold':
        return Colors.blue;
      case 'reserved':
        return Colors.orange;
      case 'deleted':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  bool _isAssetImage(String path) {
    return path.startsWith('assets/') || path.startsWith('lib/assets/');
  }

  bool _isNetworkImage(String path) {
    return path.startsWith('http://') || path.startsWith('https://');
  }

  Widget _buildSmartImage(
    String path, {
    double? height,
    double? width,
    BoxFit? fit,
  }) {
    if (path.isEmpty) return _buildErrorImage(height, width);

    if (_isAssetImage(path)) {
      return Image.asset(
        path,
        height: height,
        width: width,
        fit: fit,
        errorBuilder: (context, error, stackTrace) =>
            _buildErrorImage(height, width),
      );
    } else if (_isNetworkImage(path)) {
      return Image.network(
        path,
        height: height,
        width: width,
        fit: fit,
        errorBuilder: (context, error, stackTrace) =>
            _buildErrorImage(height, width),
      );
    } else {
      return Image.file(
        File(path),
        height: height,
        width: width,
        fit: fit,
        errorBuilder: (context, error, stackTrace) =>
            _buildErrorImage(height, width),
      );
    }
  }

  Widget _buildErrorImage(double? height, double? width) {
    return Container(
      height: height,
      width: width,
      color: Colors.grey[200],
      child: Icon(Icons.image_not_supported, size: 40, color: Colors.grey[400]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userId = context.watch<AuthCubit>().currentUserId;
    final isOwner = userId?.toString() == widget.product.ownerId;

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          if (isOwner)
            IconButton(
              icon: const Icon(Icons.edit, color: Color(0xFFFFC107)),
              onPressed: _showStatusDialog,
              tooltip: 'Edit Status',
            ),
          IconButton(
            icon: const Icon(Icons.more_horiz, color: Colors.black),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 350,
              width: double.infinity,
              color: Colors.white,
              child: Stack(
                children: [
                  Center(
                    child: _productImages.isNotEmpty
                        ? _buildSmartImage(
                            _productImages[selectedImageIndex],
                            height: 280,
                            fit: BoxFit.contain,
                          )
                        : Container(
                            height: 280,
                            color: Colors.grey[200],
                            child: Icon(
                              Icons.image,
                              size: 80,
                              color: Colors.grey[400],
                            ),
                          ),
                  ),
                  if (_productImages.length > 1)
                    Positioned(
                      right: 16,
                      top: 16,
                      child: Column(
                        children: List.generate(
                          _productImages.length > 3 ? 3 : _productImages.length,
                          (index) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: GestureDetector(
                              onTap: () {
                                setState(() {
                                  selectedImageIndex = index;
                                });
                              },
                              child: Container(
                                width: 50,
                                height: 50,
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: selectedImageIndex == index
                                        ? Colors.orange
                                        : Colors.grey[300]!,
                                    width: 2,
                                  ),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(6),
                                  child: _buildSmartImage(
                                    _productImages[index],
                                    width: 50,
                                    height: 50,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Container(
              color: Colors.white,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          widget.product.name,
                          style: const TextStyle(
                            fontSize: 25,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      if (!isOwner)
                        BlocBuilder<WishlistCubit, Map<String, dynamic>>(
                          builder: (context, state) {
                            final favorites =
                                state['favorites'] as List<dynamic>;
                            final pid = widget.product.id;
                            final isFavorite =
                                pid.isNotEmpty &&
                                favorites.any(
                                  (item) => item['productId'] == pid,
                                );

                            return IconButton(
                              icon: Icon(
                                isFavorite
                                    ? Icons.favorite
                                    : Icons.favorite_border,
                                color: isFavorite ? Colors.red : Colors.grey,
                              ),
                              onPressed: () async {
                                if (userId == null) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Please log in to add favorites',
                                      ),
                                      duration: Duration(seconds: 2),
                                    ),
                                  );
                                  return;
                                }

                                if (pid.isEmpty) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Invalid product id'),
                                      duration: Duration(seconds: 2),
                                    ),
                                  );
                                  return;
                                }

                                final cubit = context.read<WishlistCubit>();

                                if (isFavorite) {
                                  await cubit.removeFavorite(userId, pid);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Removed from favorites'),
                                      duration: Duration(seconds: 1),
                                    ),
                                  );
                                } else {
                                  await cubit.addFavorite(userId, pid);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Added to favorites'),
                                      duration: Duration(seconds: 1),
                                    ),
                                  );
                                }
                              },
                            );
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'DZD ${widget.product.price.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.orangeAccent[400],
                    ),
                  ),
                  const SizedBox(height: 20),
                  if (currentStatus != null)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Status',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if (isOwner)
                              TextButton.icon(
                                onPressed: _showStatusDialog,
                                icon: const Icon(
                                  Icons.edit,
                                  size: 16,
                                  color: Color(0xFFFFC107),
                                ),
                                label: const Text(
                                  'Edit',
                                  style: TextStyle(
                                    color: Color(0xFFFFC107),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: _getStatusColor(currentStatus!),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                _getStatusIcon(currentStatus!),
                                color: Colors.white,
                                size: 18,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                currentStatus!.toUpperCase(),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  if (widget.product.condition != null)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Condition',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFC107),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFFFFC107)),
                          ),
                          child: Text(
                            widget.product.condition!,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  const Text(
                    'Description Product',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.product.description.isNotEmpty
                        ? widget.product.description
                        : 'No description available',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[700],
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 24),
                  if (!isOwner)
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () async {
                          final currentUserId = userId;
                          final sellerId = int.tryParse(widget.product.ownerId);

                          if (currentUserId == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Please log in to send messages'),
                                duration: Duration(seconds: 2),
                              ),
                            );
                            return;
                          }

                          if (sellerId == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Invalid seller id'),
                                duration: Duration(seconds: 2),
                              ),
                            );
                            return;
                          }

                          showDialog(
                            context: context,
                            barrierDismissible: false,
                            builder: (context) => const Center(
                              child: CircularProgressIndicator(
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Color(0xFFFFC107),
                                ),
                              ),
                            ),
                          );

                          try {
                            final chatCubit = context.read<ChatCubit>();
                            final chat = await chatCubit.createChat(
                              currentUserId,
                              sellerId,
                            );

                            Navigator.of(context).pop();

                            if (chat != null && chat.chatId != null) {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ChatDetailPage(
                                    chatId: chat.chatId!,
                                    userId: currentUserId,
                                    otherUserId: sellerId,
                                    otherUserName: sellerName ?? 'Seller',
                                    otherUserAvatar: sellerAvatar ?? '',
                                  ),
                                ),
                              );
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Failed to create chat'),
                                  duration: Duration(seconds: 2),
                                ),
                              );
                            }
                          } catch (e) {
                            Navigator.of(context).pop();

                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Error: ${e.toString()}'),
                                duration: const Duration(seconds: 2),
                              ),
                            );
                          }
                        },
                        icon: const Icon(Icons.message, color: Colors.white),
                        label: const Text(
                          'Message Seller',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFFC107),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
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
}

