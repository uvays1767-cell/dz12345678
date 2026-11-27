import '../../../../core/base/base_usecase.dart';
import '../../../../core/result/result.dart';
import '../entities/product_category.dart';
import '../repositories/products_repository.dart';

class GetCategoriesUseCase extends UseCase<List<ProductCategory>, NoParams> {
  const GetCategoriesUseCase(this._repository);

  final ProductsRepository _repository;

  @override
  Future<Result<List<ProductCategory>>> call(NoParams params) =>
      _repository.getCategories();
}
