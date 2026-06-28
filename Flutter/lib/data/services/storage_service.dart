import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/auth_user.dart';

class StorageService {
  static const String _tokenKey = 'auth_token';
  static const String _roleKey = 'role';
  static const String _userKey = 'user_json';
  static const String _tokenExpiryKey = 'token_expiry';

  Future<SharedPreferences> get _prefs async => SharedPreferences.getInstance();

  Future<void> saveSession({
    required String token,
    required AuthUser user,
    required String role,
    String? tokenExpiry,
  }) async {
    final prefs = await _prefs;
    await prefs.setString(_tokenKey, token);
    await prefs.setString(_roleKey, role);
    await prefs.setString(_userKey, jsonEncode(user.toJson()));
    if (tokenExpiry != null) {
      await prefs.setString(_tokenExpiryKey, tokenExpiry);
    }
  }

  Future<String?> getToken() async => (await _prefs).getString(_tokenKey);

  Future<String?> getRole() async => (await _prefs).getString(_roleKey);

  Future<String?> getTokenExpiry() async =>
      (await _prefs).getString(_tokenExpiryKey);

  Future<AuthUser?> getUser() async {
    final raw = (await _prefs).getString(_userKey);
    if (raw == null || raw.isEmpty) return null;
    return AuthUser.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<void> clearSession() async {
    final prefs = await _prefs;
    await prefs.remove(_tokenKey);
    await prefs.remove(_roleKey);
    await prefs.remove(_userKey);
    await prefs.remove(_tokenExpiryKey);
  }
}
