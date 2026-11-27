import '../error/failure.dart';

/// Generic-результат: [Ok] с данными или [Err] с ошибкой.
sealed class Result<T> {
  const Result();

  R fold<R>(R Function(Failure failure) onFailure, R Function(T data) onSuccess) {
    final self = this;
    if (self is Ok<T>) return onSuccess(self.data);
    return onFailure((self as Err<T>).failure);
  }
}

final class Ok<T> extends Result<T> {
  const Ok(this.data);

  final T data;
}

final class Err<T> extends Result<T> {
  const Err(this.failure);

  final Failure failure;
}
