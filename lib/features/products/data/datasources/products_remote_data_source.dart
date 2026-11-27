import 'package:dio/dio.dart';

import '../../../../core/network/api_call.dart';
import '../models/category_model.dart';
import '../models/paginated_products_model.dart';
import '../models/product_model.dart';

abstract class ProductsRemoteDataSource {
  Future<PaginatedProductsModel> getProducts({
    required int limit,
    required int skip,
    String? category,
  });

  Future<List<CategoryModel>> getCategories();

  Future<ProductModel> getProductById(int id);
}

class ProductsRemoteDataSourceImpl implements ProductsRemoteDataSource {
  ProductsRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<PaginatedProductsModel> getProducts({
    required int limit,
    required int skip,
    String? category,
  }) {
    return apiCall(() async {
      final path = category == null
          ? '/products'
          : '/products/category/${Uri.encodeComponent(category)}';
      final response = await _dio.get<Map<String, dynamic>>(
        path,
        queryParameters: {'limit': limit, 'skip': skip},
      );
      return PaginatedProductsModel.fromJson(response.data!);
    });
  }

  @override
  Future<List<CategoryModel>> getCategories() {
    return apiCall(() async {
      final response = await _dio.get<List<dynamic>>('/products/categories');
      return response.data!.map(CategoryModel.fromJson).toList();
    });
  }

  @override
  Future<ProductModel> getProductById(int id) {
    return apiCall(() async {
      final response = await _dio.get<Map<String, dynamic>>('/products/$id');
      return ProductModel.fromJson(response.data!);
    });
  }
}
