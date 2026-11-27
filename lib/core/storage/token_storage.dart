import 'package:shared_preferences/shared_preferences.dart';

/// Хранит токен авторизации на устройстве.
class TokenStorage {
  TokenStorage(this._prefs);

  static const _key = 'access_token';

  final SharedPreferences _prefs;

  String? read() => _prefs.getString(_key);

  Future<void> save(String token) => _prefs.setString(_key, token);

  Future<void> delete() => _prefs.remove(_key);
}
