/// Модель data-слоя, которая умеет превращаться в сущность domain.
abstract class BaseModel<E> {
  const BaseModel();

  E toEntity();
}
