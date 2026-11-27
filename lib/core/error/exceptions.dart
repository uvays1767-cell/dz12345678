/// Исключения data-слоя. В repository они превращаются в Failure.
class AppException implements Exception {
  const AppException(this.message);

  final String message;

  @override
  String toString() => message;
}

class ServerException extends AppException {
  const ServerException(super.message, [this.statusCode]);

  final int? statusCode;
}

class NetworkException extends AppException {
  const NetworkException([super.message = 'Нет подключения к интернету']);
}

class UnauthorizedException extends AppException {
  const UnauthorizedException([super.message = 'Сессия истекла. Войдите снова']);
}
