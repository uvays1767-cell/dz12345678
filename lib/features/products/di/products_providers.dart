import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/core_providers.dart';
import '../data/datasources/products_remote_data_source.dart';
import '../data/repositories/products_repository_impl.dart';
import '../domain/entities/product.dart';
import '../domain/repositories/products_repository.dart';
import '../domain/usecases/get_categories_usecase.dart';
import '../domain/usecases/get_product_by_id_usecase.dart';
import '../domain/usecases/get_products_usecase.dart';

// Data
final productsRemoteDataSourceProvider = Provider<ProductsRemoteDataSource>(
  (ref) => ProductsRemoteDataSourceImpl(ref.watch(dioProvider)),
);

final productsRepositoryProvider = Provider<ProductsRepository>(
  (ref) => ProductsRepositoryImpl(ref.watch(productsRemoteDataSourceProvider)),
);

// Domain
final getProductsUseCaseProvider =
    Provider((ref) => GetProductsUseCase(ref.watch(productsRepositoryProvider)));

final getCategoriesUseCaseProvider =
    Provider((ref) => GetCategoriesUseCase(ref.watch(productsRepositoryProvider)));

final getProductByIdUseCaseProvider =
    Provider((ref) => GetProductByIdUseCase(ref.watch(productsRepositoryProvider)));

/// Детали одного товара для диалога (запрос /products/{id}).
final productDetailProvider = FutureProvider.autoDispose.family<Product, int>(
  (ref, id) async {
    final result = await ref.watch(getProductByIdUseCaseProvider)(id);
    return result.fold(
      (failure) => throw failure,
      (product) => product,
    );
  },
);
