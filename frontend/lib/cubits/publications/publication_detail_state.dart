import 'package:equatable/equatable.dart';
import '../../data/models/product_model.dart';

abstract class PublicationDetailState extends Equatable {
  const PublicationDetailState();

  @override
  List<Object> get props => [];
}

class PublicationDetailInitial extends PublicationDetailState {}

class PublicationDetailLoading extends PublicationDetailState {}

class PublicationDetailLoaded extends PublicationDetailState {
  final Product product;

  // We removed 'images' list because 'product.image' now holds the URL
  const PublicationDetailLoaded({required this.product});

  @override
  List<Object> get props => [product];
}

class PublicationDetailError extends PublicationDetailState {
  final String message;
  const PublicationDetailError(this.message);

  @override
  List<Object> get props => [message];
}
