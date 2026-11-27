import '../../../../core/base/base_usecase.dart';
import '../../../../core/result/result.dart';
import '../entities/product.dart';
import '../repositories/products_repository.dart';

class GetProductByIdUseCase extends UseCase<Product, int> {
  const GetProductByIdUseCase(this._repository);

  final ProductsRepository _repository;

  @override
  Future<Result<Product>> call(int params) => _repository.getProductById(params);
}
