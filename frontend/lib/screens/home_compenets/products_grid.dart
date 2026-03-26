import 'package:flutter/material.dart';
import '../../cubits/home_cubit.dart';
import 'package:project/widgets/product_card.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ProductsGrid extends StatelessWidget {
  final int? userId;
  const ProductsGrid({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeCubit, Map<String, dynamic>>(
      builder: (context, state) {
        final stateStatus = state['state'] as String;
        final products = state['products'] as List<dynamic>;
        final productImages = state['productImages'] as List<dynamic>;
        final message = state['message'] as String;

        // Loading state
        if (stateStatus == 'loading') {
          return const Padding(
            padding: EdgeInsets.all(50),
            child: Center(
              child: CircularProgressIndicator(
                color: Color(0xFFFFC107),
              ),
            ),
          );
        }

        // Error state
        if (stateStatus == 'error') {
          return Padding(
            padding: const EdgeInsets.all(50),
            child: Center(
              child: Column(
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 60,
                    color: Colors.red,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Error: $message',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.red),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => context.read<HomeCubit>().load(userId, null),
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
            ),
          );
        }

        // Empty state (no products found)
        if (products.isEmpty) {
          return Padding(
            padding: const EdgeInsets.all(50),
            child: Center(
              child: Column(
                children: [
                  Icon(
                    Icons.search_off,
                    size: 80,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    message.isNotEmpty ? message : 'No products found',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () => context.read<HomeCubit>().load(userId, null),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFFC107),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                    ),
                    child: const Text(
                      'Show All Products',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        // Success state - show products grid
        return Padding(
          padding: const EdgeInsets.all(16),
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.65,
            ),
            itemCount: products.length,
            itemBuilder: (_, i) => ProductCard(
              productImage: productImages[i],
              product: products[i],
              userId: userId
            ),
          ),
        );
      },
    );
  }
}