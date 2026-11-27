import 'package:equatable/equatable.dart';

import '../../../../core/base/base_usecase.dart';
import '../../../../core/result/result.dart';
import '../entities/paginated_products.dart';
import '../repositories/products_repository.dart';

class GetProductsParams extends Equatable {
  const GetProductsParams({required this.limit, required this.skip, this.category});

  final int limit;
  final int skip;
  final String? category;

  @override
  List<Object?> get props => [limit, skip, category];
}

class GetProductsUseCase extends UseCase<PaginatedProducts, GetProductsParams> {
  const GetProductsUseCase(this._repository);

  final ProductsRepository _repository;

  @override
  Future<Result<PaginatedProducts>> call(GetProductsParams params) {
    return _repository.getProducts(
      limit: params.limit,
      skip: params.skip,
      category: params.category,
    );
  }
}
