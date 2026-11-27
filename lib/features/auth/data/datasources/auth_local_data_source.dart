import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/storage/token_storage.dart';
import '../models/user_model.dart';

abstract class AuthLocalDataSource {
  String? getToken();

  Future<void> saveToken(String token);

  UserModel? getUser();

  Future<void> saveUser(UserModel user);

  /// Удаляет токен и данные пользователя (выход).
  Future<void> clear();
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  AuthLocalDataSourceImpl({
    required SharedPreferences prefs,
    required TokenStorage tokenStorage,
  })  : _prefs = prefs,
        _tokenStorage = tokenStorage;

  static const _userKey = 'cached_user';

  final SharedPreferences _prefs;
  final TokenStorage _tokenStorage;

  @override
  String? getToken() => _tokenStorage.read();

  @override
  Future<void> saveToken(String token) => _tokenStorage.save(token);

  @override
  UserModel? getUser() {
    final raw = _prefs.getString(_userKey);
    if (raw == null) return null;
    try {
      return UserModel.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> saveUser(UserModel user) =>
      _prefs.setString(_userKey, jsonEncode(user.toJson()));

  @override
  Future<void> clear() async {
    await _tokenStorage.delete();
    await _prefs.remove(_userKey);
  }
}
