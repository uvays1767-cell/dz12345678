import '../../../../core/base/repository_guard.dart';
import '../../../../core/extensions/model_extensions.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/paginated_products.dart';
import '../../domain/entities/product.dart';
import '../../domain/entities/product_category.dart';
import '../../domain/repositories/products_repository.dart';
import '../datasources/products_remote_data_source.dart';

class ProductsRepositoryImpl with RepositoryGuard implements ProductsRepository {
  ProductsRepositoryImpl(this._remote);

  final ProductsRemoteDataSource _remote;

  @override
  Future<Result<PaginatedProducts>> getProducts({
    required int limit,
    required int skip,
    String? category,
  }) {
    return guard(() async {
      final model = await _remote.getProducts(limit: limit, skip: skip, category: category);
      return model.toEntity();
    });
  }

  @override
  Future<Result<List<ProductCategory>>> getCategories() {
    return guard(() async => (await _remote.getCategories()).toEntities());
  }

  @override
  Future<Result<Product>> getProductById(int id) {
    return guard(() async => (await _remote.getProductById(id)).toEntity());
  }
}
