import '../base/base_model.dart';

extension ModelIterableX<E> on Iterable<BaseModel<E>> {
  /// Список моделей -> список сущностей.
  List<E> toEntities() => map((model) => model.toEntity()).toList();
}
