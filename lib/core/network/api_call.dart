import 'package:dio/dio.dart';

import '../error/exceptions.dart';

/// Выполняет запрос и превращает DioException в наши исключения.
Future<T> apiCall<T>(Future<T> Function() call) async {
  try {
    return await call();
  } on DioException catch (e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        throw const NetworkException();
      case DioExceptionType.badResponse:
        final code = e.response?.statusCode;
        final message = _extractMessage(e.response?.data);
        if (code == 401 || code == 403) {
          throw UnauthorizedException(message ?? 'Сессия истекла. Войдите снова');
        }
        throw ServerException(message ?? 'Ошибка сервера ($code)', code);
      default:
        throw ServerException(e.message ?? 'Неизвестная ошибка');
    }
  }
}

String? _extractMessage(dynamic data) {
  if (data is Map && data['message'] is String) return data['message'] as String;
  return null;
}
