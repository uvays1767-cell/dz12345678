import 'package:equatable/equatable.dart';

class ProductCategory extends Equatable {
  const ProductCategory({required this.slug, required this.name});

  /// Идентификатор для запроса: /products/category/{slug}
  final String slug;

  /// Название для показа пользователю.
  final String name;

  @override
  List<Object?> get props => [slug, name];
}
