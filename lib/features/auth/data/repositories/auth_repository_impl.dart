import '../../../../core/base/repository_guard.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_data_source.dart';
import '../datasources/auth_remote_data_source.dart';

class AuthRepositoryImpl with RepositoryGuard implements AuthRepository {
  AuthRepositoryImpl({
    required AuthRemoteDataSource remote,
    required AuthLocalDataSource local,
  })  : _remote = remote,
        _local = local;

  final AuthRemoteDataSource _remote;
  final AuthLocalDataSource _local;

  @override
  Future<Result<User>> login({
    required String username,
    required String password,
  }) {
    return guard<User>(() async {
      final session = await _remote.login(username: username, password: password);
      await _local.saveToken(session.token);
      await _local.saveUser(session.user);
      return session.user.toEntity();
    });
  }

  @override
  Future<Result<User?>> restoreSession() {
    return guard<User?>(() async {
      if (_local.getToken() == null) return null; // раньше не входил

      try {
        final user = await _remote.getMe();
        await _local.saveUser(user);
        return user.toEntity();
      } on UnauthorizedException {
        // Токен просрочен или недействителен - показываем экран логина.
        await _local.clear();
        return null;
      } on NetworkException {
        // Нет интернета: пускаем по сохранённым данным.
        return _local.getUser()?.toEntity();
      }
    });
  }

  @override
  Future<Result<void>> logout() => guard<void>(() => _local.clear());
}
