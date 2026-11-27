import 'package:equatable/equatable.dart';

import '../../../../core/base/base_usecase.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/extensions/string_extensions.dart';
import '../../../../core/result/result.dart';
import '../entities/user.dart';
import '../repositories/auth_repository.dart';

class LoginParams extends Equatable {
  const LoginParams({required this.username, required this.password});

  final String username;
  final String password;

  @override
  List<Object?> get props => [username, password];
}

class LoginUseCase extends UseCase<User, LoginParams> {
  const LoginUseCase(this._repository);

  final AuthRepository _repository;

  @override
  Future<Result<User>> call(LoginParams params) {
    if (params.username.isBlank || params.password.isBlank) {
      return Future.value(const Err(ValidationFailure('Введите логин и пароль')));
    }
    return _repository.login(
      username: params.username.trim(),
      password: params.password,
    );
  }
}
