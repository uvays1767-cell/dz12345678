import '../../../../core/result/result.dart';
import '../entities/user.dart';

abstract class AuthRepository {
  /// Логин: сохраняет токен и возвращает пользователя.
  Future<Result<User>> login({required String username, required String password});

  /// Проверка сохранённой сессии при запуске приложения.
  /// Ok(null) - пользователь не входил или токен недействителен.
  Future<Result<User?>> restoreSession();

  Future<Result<void>> logout();
}
