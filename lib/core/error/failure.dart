import 'package:equatable/equatable.dart';

/// Ошибки, которые видят domain и presentation.
abstract class Failure extends Equatable implements Exception {
  const Failure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

class ServerFailure extends Failure {
  const ServerFailure(super.message);
}

class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'Нет подключения к интернету']);
}

class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure([super.message = 'Сессия истекла. Войдите снова']);
}

class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}
