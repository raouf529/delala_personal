import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repositories/product_repository.dart';
import 'publication_detail_state.dart';

class PublicationDetailCubit extends Cubit<PublicationDetailState> {
  final ProductRepository productRepository;

  PublicationDetailCubit({required this.productRepository})
    : super(PublicationDetailInitial());

  // Note: productId is now a String (e.g., "prod_123")
  Future<void> loadProductDetails(String productId) async {
    emit(PublicationDetailLoading());
    try {
      // The API returns the Product including the Image URL
      final product = await productRepository.getProductById(productId);

      if (product == null) {
        emit(const PublicationDetailError("Product not found"));
        return;
      }

      emit(PublicationDetailLoaded(product: product));
    } catch (e) {
      emit(PublicationDetailError("Failed to load details: $e"));
    }
  }
}
