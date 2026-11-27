import '../../../../core/result/result.dart';
import '../entities/paginated_products.dart';
import '../entities/product.dart';
import '../entities/product_category.dart';

abstract class ProductsRepository {
  /// Страница товаров. Если [category] задана - только эта категория.
  Future<Result<PaginatedProducts>> getProducts({
    required int limit,
    required int skip,
    String? category,
  });

  Future<Result<List<ProductCategory>>> getCategories();

  Future<Result<Product>> getProductById(int id);
}
