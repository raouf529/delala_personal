import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tabler_icons/tabler_icons.dart';
import 'package:project/data/models/product_model.dart';
import 'package:project/data/models/user_model.dart';
import 'package:project/data/repositories/product_repository.dart';
import 'package:project/data/repositories/user_repository.dart';
import 'package:project/screens/editprofile.dart';
import 'package:project/screens/login.dart';
import 'package:project/screens/messages.dart';
import 'package:project/widgets/navbar.dart';
import 'package:project/widgets/product_card.dart';
import 'package:project/cubits/auth/auth_cubit.dart';
import 'package:project/cubits/chat/chat_cubit.dart';
import 'package:project/cubits/home_cubit.dart';
import 'package:project/cubits/profile/profile_cubit.dart';
import 'package:project/cubits/profile/profile_states.dart';
import 'package:project/src/generated/l10n/app_localizations.dart';

class ProfilePage extends StatelessWidget {
  final User? user;
  final int? userId; // userId parameter for direct navigation
  final List<Product>? userProducts;

  const ProfilePage({super.key, this.user, this.userId, this.userProducts});

  @override
  Widget build(BuildContext context) {
    final authCubit = context.read<AuthCubit>();
    final int? authUserId = authCubit.currentUserId;
    final String? authToken = authCubit.authToken;

    // Priority: userId > user.userId > authUserId
    final int targetUserId = userId ?? user?.userId ?? authUserId ?? 0;

    if (targetUserId == 0) {
      return const _NotLoggedInView();
    }

    // Create UserRepository and set auth token
    final userRepository = UserRepository();
    if (authToken != null) {
      userRepository.setAuthToken(authToken);
    }

    return BlocProvider(
      create: (context) => ProfileCubit(
        userRepository: userRepository,
        homeCubit: context.read<HomeCubit>(),
        productRepository: ProductRepository(),
      )..loadProfile(targetUserId, authUserId),
      child: const _ProfileView(),
    );
  }
}

class _ProfileView extends StatefulWidget {
  const _ProfileView();

  @override
  State<_ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<_ProfileView> {

  List<Product> _displayProducts = [];
  bool _productsLoaded = false;

  Future<void> _fetchUserProducts(int userId) async {
    if (_productsLoaded) return;

    try {
      debugPrint('🔍 Fetching products for userId: $userId');
      final cubit = context.read<ProfileCubit>();
      final productsData = await cubit.getUserProducts(userId);
      
      debugPrint('📦 Received ${productsData.length} products from API');
      debugPrint('🔍 Full products data: $productsData');
      
      final productsWithImages = <Product>[];

      for (final item in productsData) {
        if (item == null) continue;

        debugPrint('🔍 Processing product item: $item');
        
        // Simply use Product.fromJson which handles 'images' field automatically
        final productMap = item is Map<String, dynamic>
            ? item
            : Map<String, dynamic>.from(item);
        
        final product = Product.fromJson(productMap);
        debugPrint('✅ Created product: id=${product.id}, images count=${product.images.length}, images=${product.images}');
        productsWithImages.add(product);
      }

      debugPrint('✅ Total products with images: ${productsWithImages.length}');

      if (mounted) {
        setState(() {
          _displayProducts = productsWithImages;
          _productsLoaded = true;
        });
      }
    } catch (e) {
      debugPrint("❌ Error loading user products: $e");
    }
  }

  Future<void> _handleDeleteProduct(String productId) async {
    try {
      final ok = await context.read<ProfileCubit>().deleteProduct(productId);
      if (mounted) {
        if (ok) {
          setState(() {
            _displayProducts.removeWhere((product) => product.id == productId);
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(AppLocalizations.of(context)!.productDeleted),
              backgroundColor: Colors.green,
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(AppLocalizations.of(context)!.productDeleteFailed),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.productDeleteFailed),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _startChat(User targetUser) async {
    final currentUserId = context.read<AuthCubit>().currentUserId;

    if (currentUserId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.pleaseLogInFirst)),
      );
      return;
    }

    if (targetUser.userId == currentUserId) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.cannotMessageYourself),
        ),
      );
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(color: Color(0xFFFFC107)),
      ),
    );

    try {
      final chatCubit = context.read<ChatCubit>();
      final chat = await chatCubit.createChat(
        currentUserId,
        targetUser.userId!,
      );

      Navigator.of(context).pop();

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
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${AppLocalizations.of(context)!.error}: ${e.toString()}',
          ),
        ),
      );
    }
  }

  void _reloadProfile() {
    debugPrint('🔄 _reloadProfile called');
    final state = context.read<ProfileCubit>().state;
    if (state is ProfileLoaded) {
      final authUserId = context.read<AuthCubit>().currentUserId;
      debugPrint('🔄 Calling loadProfile with userId: ${state.user.userId}');
      context.read<ProfileCubit>().loadProfile(state.user.userId!, authUserId);
      setState(() {
        _productsLoaded = false;
        debugPrint('🔄 Set _productsLoaded to false, will reload products');
      });
    } else {
      debugPrint('❌ _reloadProfile: State is not ProfileLoaded, state=$state');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(253, 253, 253, 253),
      // Add a test button somewhere in your app
      body: BlocConsumer<ProfileCubit, ProfileState>(
        listener: (context, state) {
          if (state is ProfileLoaded && !_productsLoaded) {
            _fetchUserProducts(state.user.userId!);
          }
        },
        builder: (context, state) {
          if (state is ProfileLoading) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFFFFC107)),
            );
          }

          if (state is ProfileError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    TablerIcons.alert_circle,
                    size: 60,
                    color: Colors.red,
                  ),
                  const SizedBox(height: 20),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Text(
                      state.message,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFFC107),
                      foregroundColor: Colors.white,
                    ),
                    child: Text(AppLocalizations.of(context)!.back),
                  ),
                ],
              ),
            );
          }

          if (state is ProfileLoaded) {
            final user = state.user;
            final isMe = state.isCurrentUser;
            final isFollowing = state.isFollowing;
            final followers = state.followersCount;
            final following = state.followingCount;

            return SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 100),
                child: Column(
                  children: [
                    // Header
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
                          if (isMe)
                            Row(
                              children: [
                                IconButton(
                                  onPressed: () async {
                                    await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            EditProfilePage(currentUser: user),
                                      ),
                                    );
                                    _reloadProfile();
                                  },
                                  icon: const Icon(
                                    TablerIcons.pencil,
                                    color: Colors.white,
                                    size: 28,
                                  ),
                                ),
                                IconButton(
                                  onPressed: () {
                                    context.read<AuthCubit>().logout();
                                    Navigator.of(context).pushAndRemoveUntil(
                                      MaterialPageRoute(
                                        builder: (context) => const LoginPage(),
                                      ),
                                      (route) => false,
                                    );
                                  },
                                  icon: const Icon(
                                    TablerIcons.logout,
                                    color: Colors.white,
                                    size: 28,
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),

                    // Profile Card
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

                              // User Info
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

                              // Stats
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
                                    ),
                                    Container(
                                      width: 1,
                                      height: 40,
                                      color: Colors.grey[300],
                                    ),
                                    _buildStatItem(
                                      following.toString(),
                                      AppLocalizations.of(context)!.following,
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 10),

                              // Action Buttons (only when viewing other users)
                              if (!isMe)
                                Row(
                                  children: [
                                    Expanded(
                                      child: ElevatedButton(
                                        onPressed: () {
                                          final currentUserId = context
                                              .read<AuthCubit>()
                                              .currentUserId;
                                          if (currentUserId != null) {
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
                                              SnackBar(
                                                content: Text(
                                                  AppLocalizations.of(
                                                    context,
                                                  )!.pleaseLogInFirst,
                                                ),
                                              ),
                                            );
                                          }
                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: isFollowing
                                              ? Colors.grey
                                              : const Color(0xFFFFC107),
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
                                              ? AppLocalizations.of(
                                                  context,
                                                )!.unfollow
                                              : AppLocalizations.of(
                                                  context,
                                                )!.follow,
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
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

                    // Publications Grid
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
                                        childAspectRatio: 0.55,
                                    ),
                                itemCount: _displayProducts.length,
                                itemBuilder: (context, index) {
                                  final product = _displayProducts[index];
                                  final authUserId = context
                                      .read<AuthCubit>()
                                      .currentUserId;

                                  // Convert list of image URLs to map format expected by ProductCard
                                  final productImages = product.images.isNotEmpty
                                      ? product.images
                                            .map((imagePath) => {
                                                  'imagePath': imagePath
                                                })
                                            .toList()
                                      : null;

                                  return isMe
                                      ? ProductCard(
                                          product: product,
                                          productImage: productImages,
                                          userId: authUserId,
                                          isOwnProfile: true,
                                          onDeleteProduct: (pid) => _showDeleteConfirmation(product.id),
                                          onProductUpdated: _reloadProfile,
                                        )
                                      : ProductCard(
                                          product: product,
                                          productImage: productImages,
                                          userId: authUserId,
                                          isOwnProfile: false,
                                        );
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

          return const SizedBox();
        },
      ),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: 4,
        context: context,
      ),
    );
  }

  // --- Helper Widgets ---
  Widget _buildAvatar(User user) {
    if (user.profilePhoto != null && user.profilePhoto!.isNotEmpty) {
      // Profile photos are now always Firebase Storage URLs (http/https)
      return Image.network(
        user.profilePhoto!,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stacktrace) => _buildDefaultAvatar(user),
      );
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
  void _showDeleteConfirmation(String productId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context)!.deleteProduct),
        content: Text(AppLocalizations.of(context)!.deleteProductConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppLocalizations.of(context)!.cancel),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _handleDeleteProduct(productId);
            },
            child: Text(
              AppLocalizations.of(context)!.delete,
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}

// Not Logged In View
class _NotLoggedInView extends StatelessWidget {
  const _NotLoggedInView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              TablerIcons.user_off,
              size: 60,
              color: Color(0xFFFFC107),
            ),
            const SizedBox(height: 20),
            Text(AppLocalizations.of(context)!.notLoggedIn),
            const SizedBox(height: 10),
            TextButton(
              onPressed: () => Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginPage()),
                (r) => false,
              ),
              child: Text(AppLocalizations.of(context)!.signIn),
            ),
          ],
        ),
      ),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: 4,
        context: context,
      ),
    );
  }
}


