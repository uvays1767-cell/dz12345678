import 'package:equatable/equatable.dart';

import '../result/result.dart';

/// Базовый UseCase: [T] - результат, [P] - параметры.
abstract class UseCase<T, P> {
  const UseCase();

  Future<Result<T>> call(P params);
}

class NoParams extends Equatable {
  const NoParams();

  @override
  List<Object?> get props => [];
}
