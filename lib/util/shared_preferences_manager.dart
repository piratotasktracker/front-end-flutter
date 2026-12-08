import 'package:shared_preferences/shared_preferences.dart';

class SharedPreferencesManager {
  const SharedPreferencesManager({required this.prefs});

  final SharedPreferences prefs;

  Future<void> setToken(String token) => prefs.setString(_PrefKeys.token, token);

  Future<void> removeToken() => prefs.remove(_PrefKeys.token);

  String? getToken() => prefs.getString(_PrefKeys.token);
}

class _PrefKeys {
  static const String token = 'token';
}
