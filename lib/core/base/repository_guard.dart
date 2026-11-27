import '../error/exceptions.dart';
import '../error/failure.dart';
import '../result/result.dart';

/// Общая логика repository: выполняет действие и превращает
/// исключения data-слоя в Failure.
mixin RepositoryGuard {
  Future<Result<T>> guard<T>(Future<T> Function() action) async {
    try {
      return Ok(await action());
    } on UnauthorizedException catch (e) {
      return Err(UnauthorizedFailure(e.message));
    } on NetworkException catch (e) {
      return Err(NetworkFailure(e.message));
    } on ServerException catch (e) {
      return Err(ServerFailure(e.message));
    } on Failure catch (f) {
      return Err(f);
    } catch (_) {
      return const Err(ServerFailure('Не удалось обработать ответ сервера'));
    }
  }
}
