import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import '../data/repositories/category_repository.dart';
import '../data/models/category_model.dart';
import '../data/repositories/product_image_repository.dart';
import '../data/repositories/product_repository.dart';
import '../data/models/product_model.dart';

class HomeCubit extends Cubit<Map<String, dynamic>> {
  late final CategoryRepository categoryRepo;
  late final ProductImageRepository productImageRepo;
  late final ProductRepository productRepo;

  HomeCubit()
      : super({
          'categories': [],
          'productImages': [],
          'products': [],
          'state': 'loading',
          'message': ''
        }) {
    categoryRepo = GetIt.I<CategoryRepository>();
    productImageRepo = GetIt.I<ProductImageRepository>();
    productRepo = GetIt.I<ProductRepository>();
  }

  Future<bool> load(int? userId, String? categoryName) async {
    emit({
      ...state,
      'state': 'loading',
      'message': '',
      'categories': [],
      'products': [],
      'productImages': []
    });
    try {
      final categories = await categoryRepo.getAllCategories();

      List<Product> products = await productRepo.getAllProducts();

      final currentUserId = userId?.toString();

      // Filter out deleted products (null safe and case insensitive)
      products = products
          .where((product) =>
              product.status?.toLowerCase() != 'deleted' &&
              (currentUserId == null || product.ownerId != currentUserId))
          .toList();

      if (categoryName != null && categoryName.isNotEmpty) {
        final selectedCategory = categories.firstWhere(
          (cat) => cat.categoryName == categoryName,
          orElse: () => Category(categoryName: ''),
        );

        if (selectedCategory.categoryId != null) {
            products = products
              .where((product) =>
                product.categoryId == selectedCategory.categoryId?.toString())
              .toList();
        } else {
          products = [];
        }
      }

      // Convert product images from API to format expected by ProductCard
      final productImages = products.map((product) {
        return product.images.map((imagePath) => {
          'imagePath': imagePath
        }).toList();
      }).toList();

      emit({
        ...state,
        'categories': categories,
        'products': products,
        'productImages': productImages,
        'state': 'done',
        'message': products.isEmpty && categoryName != null
            ? 'No products found in "$categoryName" category'
            : ''
      });
    } catch (e) {
      emit({
        ...state,
        'state': 'error',
        'message': e.toString(),
        'categories': [],
        'products': [],
        'productImages': []
      });
    }
    return true;
  }

  // Search products by query
  Future<bool> searchProducts(String query, int? userId) async {
    emit({...state, 'state': 'loading', 'message': ''});
    try {
      final categories = await categoryRepo.getAllCategories();

      List<Product> products = await productRepo.getAllProducts();

      final currentUserId = userId?.toString();

        // Filter out deleted products (null safe and case insensitive)
        products = products
          .where((product) =>
            product.status?.toLowerCase() != 'deleted' &&
            (currentUserId == null || product.ownerId != currentUserId))
          .toList();

      final lowercaseQuery = query.toLowerCase();
      products = products.where((product) {
        final productName = product.name.toLowerCase();
        final description = product.description.toLowerCase();
        final condition = product.condition?.toLowerCase() ?? '';
        final status = product.status?.toLowerCase() ?? '';

        return productName.contains(lowercaseQuery) ||
            description.contains(lowercaseQuery) ||
            condition.contains(lowercaseQuery) ||
            status.contains(lowercaseQuery);
      }).toList();

      // Convert product images from API to format expected by ProductCard
      final productImages = products.map((product) {
        return product.images.map((imagePath) => {
          'imagePath': imagePath
        }).toList();
      }).toList();

      emit({
        ...state,
        'categories': categories,
        'products': products,
        'productImages': productImages,
        'state': 'done',
        'message': products.isEmpty ? 'No products found for "$query"' : ''
      });
    } catch (e) {
      emit({
        ...state,
        'state': 'error',
        'message': e.toString(),
        'categories': [],
        'products': [],
        'productImages': []
      });
    }
    return true;
  }
}
