import 'dart:io'; // Needed for File
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:project/data/models/category_model.dart';
import 'package:project/data/models/location_model.dart';
import '../../data/models/product_model.dart';
import '../../data/repositories/product_repository.dart';
import '../../data/repositories/category_repository.dart';
import '../../data/repositories/location_repository.dart';
import 'publication_state.dart';

class PublishCubit extends Cubit<PublishState> {
  final ProductRepository productRepository;
  final CategoryRepository categoryRepository;
  final LocationRepository locationRepository;

  PublishCubit({
    required this.productRepository,
    required this.categoryRepository,
    required this.locationRepository,
  }) : super(PublishInitial());

  // 1. Load Dropdowns
  Future<void> loadResources() async {
    emit(PublishLoading());
    try {
      final results = await Future.wait([
        categoryRepository.getAllCategories(),
        locationRepository.getAllLocations(),
      ]);

      emit(
        PublishFormReady(
          categories: results[0] as List<Category>,
          locations: results[1] as List<Location>,
        ),
      );
    } catch (e) {
      emit(PublishError("Failed to load form resources: $e"));
    }
  }

  // 2. Submit the Product (Create)
  Future<void> publishProduct({
    required Product product,
    required List<File> imageFiles, // Changed to List
  }) async {
    emit(PublishLoading());
    try {
      await productRepository.createProduct(product, imageFiles);
      emit(PublishSuccess());
    } catch (e) {
      emit(PublishError("Failed to publish: $e"));
    }
  }

  // 3. Update Product
  Future<void> updateProduct({
    required Product product,
    File? newImageFile, // Optional: Only if user picked a new image
  }) async {
    emit(PublishLoading());
    try {
      // You will need to add an 'updateProduct' method to your Repository
      // that handles Multipart requests similar to createProduct
      // await productRepository.updateProduct(product, newImageFile);

      emit(PublishSuccess());
    } catch (e) {
      emit(PublishError("Failed to update: $e"));
    }
  }
}
