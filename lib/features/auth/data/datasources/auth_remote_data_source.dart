import 'package:dio/dio.dart';

import '../../../../core/network/api_call.dart';
import '../models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<({UserModel user, String token})> login({
    required String username,
    required String password,
  });

  /// Текущий пользователь по токену (токен добавляет interceptor).
  Future<UserModel> getMe();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  AuthRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<({UserModel user, String token})> login({
    required String username,
    required String password,
  }) {
    return apiCall(() async {
      final response = await _dio.post<Map<String, dynamic>>(
        '/auth/login',
        data: {
          'username': username,
          'password': password,
          'expiresInMins': 43200, // 30 дней
        },
      );
      final json = response.data!;
      // В новой версии API поле называется accessToken, в старой - token.
      final token = (json['accessToken'] ?? json['token']) as String;
      return (user: UserModel.fromJson(json), token: token);
    });
  }

  @override
  Future<UserModel> getMe() {
    return apiCall(() async {
      final response = await _dio.get<Map<String, dynamic>>('/auth/me');
      return UserModel.fromJson(response.data!);
    });
  }
}
