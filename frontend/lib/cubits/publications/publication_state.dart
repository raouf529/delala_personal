import 'package:equatable/equatable.dart';
import '../../data/models/category_model.dart';
import '../../data/models/location_model.dart';

abstract class PublishState extends Equatable {
  const PublishState();
  @override
  List<Object> get props => [];
}

class PublishInitial extends PublishState {}

class PublishLoading extends PublishState {}

class PublishFormReady extends PublishState {
  final List<Category> categories;
  final List<Location> locations;

  const PublishFormReady({
    this.categories = const [],
    this.locations = const [],
  });

  @override
  List<Object> get props => [categories, locations];
}

class PublishSuccess extends PublishState {}

class PublishError extends PublishState {
  final String message;
  const PublishError(this.message);
  @override
  List<Object> get props => [message];
}
