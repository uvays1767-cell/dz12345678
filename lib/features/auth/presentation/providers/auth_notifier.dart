import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/base/base_usecase.dart';
import '../../di/auth_providers.dart';
import '../../domain/entities/user.dart';
import '../../domain/usecases/login_usecase.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthState extends Equatable {
  const AuthState({
    this.status = AuthStatus.unknown,
    this.user,
    this.isLoading = false,
    this.errorMessage,
  });

  final AuthStatus status;
  final User? user;
  final bool isLoading;
  final String? errorMessage;

  AuthState copyWith({bool? isLoading, String? errorMessage, bool clearError = false}) {
    return AuthState(
      status: status,
      user: user,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [status, user, isLoading, errorMessage];
}

final authProvider = NotifierProvider<AuthNotifier, AuthState>(AuthNotifier.new);

class AuthNotifier extends Notifier<AuthState> {
  @override
  AuthState build() {
    // При запуске проверяем: входил ли пользователь раньше.
    Future.microtask(restoreSession);
    return const AuthState();
  }

  Future<void> restoreSession() async {
    final result = await ref.read(restoreSessionUseCaseProvider)(const NoParams());
    result.fold(
      (failure) {
        state = const AuthState(status: AuthStatus.unauthenticated);
      },
      (user) {
        state = user == null
            ? const AuthState(status: AuthStatus.unauthenticated)
            : AuthState(status: AuthStatus.authenticated, user: user);
      },
    );
  }

  Future<void> login(String username, String password) async {
    if (state.isLoading) return;
    state = state.copyWith(isLoading: true, clearError: true);

    final result = await ref.read(loginUseCaseProvider)(
      LoginParams(username: username, password: password),
    );
    result.fold(
      (failure) {
        state = state.copyWith(isLoading: false, errorMessage: failure.message);
      },
      (user) {
        state = AuthState(status: AuthStatus.authenticated, user: user);
      },
    );
  }

  Future<void> logout() async {
    await ref.read(logoutUseCaseProvider)(const NoParams());
    state = const AuthState(status: AuthStatus.unauthenticated);
  }
}
