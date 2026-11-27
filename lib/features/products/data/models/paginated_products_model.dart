import '../../../../core/base/base_model.dart';
import '../../../../core/extensions/model_extensions.dart';
import '../../domain/entities/paginated_products.dart';
import 'product_model.dart';

class PaginatedProductsModel extends BaseModel<PaginatedProducts> {
  const PaginatedProductsModel({
    required this.products,
    required this.total,
    required this.skip,
    required this.limit,
  });

  final List<ProductModel> products;
  final int total;
  final int skip;
  final int limit;

  factory PaginatedProductsModel.fromJson(Map<String, dynamic> json) =>
      PaginatedProductsModel(
        products: (json['products'] as List<dynamic>)
            .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
            .toList(),
        total: (json['total'] as num).toInt(),
        skip: (json['skip'] as num).toInt(),
        limit: (json['limit'] as num).toInt(),
      );

  @override
  PaginatedProducts toEntity() => PaginatedProducts(
        products: products.toEntities(),
        total: total,
        skip: skip,
        limit: limit,
      );
}
