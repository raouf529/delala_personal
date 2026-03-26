import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:project/cubits/home_cubit.dart';
import 'package:project/screens/sidemenue.dart';
import 'package:project/widgets/navbar.dart';
import 'home_compenets/search_section.dart';
import 'home_compenets/publicity_section.dart';
import 'home_compenets/sponsor_section.dart';
import 'home_compenets/products_grid.dart';
import '../cubits/auth/auth_cubit.dart';
import '../cubits/publications/publication_cubit.dart';
import '../cubits/publications/publication_state.dart';
import '../src/generated/l10n/app_localizations.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int? userId;

  final ScrollController _scrollController = ScrollController();
  final GlobalKey _productsKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _refreshData();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _refreshData() async {
    userId = context.read<AuthCubit>().currentUserId;
    context.read<HomeCubit>().load(userId, null);
    context.read<PublishCubit>().loadResources();
  }

  /// ✅ Scroll safely to products section
  void _scrollToProducts() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = _productsKey.currentContext;
      if (ctx != null) {
        Scrollable.ensureVisible(
          ctx,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    userId = context.read<AuthCubit>().currentUserId;

    return Scaffold(
      backgroundColor: Colors.white,
      drawer: const CustomDrawer(),

      appBar: AppBar(
        backgroundColor: const Color(0xFFFFC107),
        centerTitle: true,
        title: Column(
          children: [
            Text(
              loc.appName.toUpperCase(),
              style: const TextStyle(fontSize: 16, color: Colors.white70),
            ),
            Text(
              loc.homeTitle,
              style: const TextStyle(fontSize: 12, color: Colors.white),
            ),
          ],
        ),
      ),

      body: RefreshIndicator(
        onRefresh: _refreshData,
        color: const Color(0xFFFFC107),
        child: SingleChildScrollView(
          controller: _scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            children: [
              SearchSection(userId: userId),
              const PublicitySection(),
              const SponsoredSection(),

              // ================= CATEGORIES =================
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ======= TITLE + SEE ALL =======
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          loc.categories,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            context.read<HomeCubit>().load(userId, null);
                            _scrollToProducts(); // ✅ scroll like category tap
                          },
                          child: Text(
                            loc.seeAll,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFFFFC107),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),

                    // ======= CATEGORY LIST =======
                    BlocBuilder<PublishCubit, PublishState>(
                      builder: (context, state) {
                        if (state is! PublishFormReady ||
                            state.categories.isEmpty) {
                          return const SizedBox(height: 40);
                        }

                        return BlocBuilder<HomeCubit, Map<String, dynamic>>(
                          builder: (context, homeState) {
                            final selected = homeState['category'];

                            return SizedBox(
                              height: 44,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                itemCount: state.categories.length,
                                separatorBuilder: (context, index) =>
                                    const SizedBox(width: 8),
                                itemBuilder: (context, index) {
                                  final cat = state.categories[index];
                                  final isActive = cat.categoryName == selected;

                                  return GestureDetector(
                                    onTap: () {
                                      context.read<HomeCubit>().load(
                                        userId,
                                        cat.categoryName,
                                      );
                                      _scrollToProducts(); // ✅
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isActive
                                            ? const Color(0xFFFFC107)
                                            : const Color(0xFFF5F5F5),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Text(
                                        cat.categoryName,
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                          color: isActive
                                              ? Colors.white
                                              : Colors.black54,
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // ================= PRODUCTS =================
              Container(
                key: _productsKey, // ✅ anchor
                child: ProductsGrid(userId: userId),
              ),
            ],
          ),
        ),
      ),

      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: 0,
        context: context,
      ),
    );
  }
}
