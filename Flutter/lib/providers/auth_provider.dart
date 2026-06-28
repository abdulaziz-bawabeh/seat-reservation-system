import 'package:flutter/material.dart';

import '../data/models/auth_user.dart';
import '../data/models/login_response.dart';
import '../data/services/auth_service.dart';
import '../data/services/storage_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService authService;
  final StorageService storageService;

  bool initialized = false;
  bool isLoading = false;

  AuthUser? user;
  String? token;
  String? role;
  String? tokenExpiryAt;
  String? secret;
  String? otpauthUrl;
  String? note;

  AuthProvider({
    required this.authService,
    required this.storageService,
  }) {
    _restoreSession();
  }

  bool get isLoggedIn => token != null && user != null;
  bool get isAdmin => role == 'admin';
  bool get isUser => role == 'user';

  Future<void> _restoreSession() async {
    token = await storageService.getToken();
    role = await storageService.getRole();
    tokenExpiryAt = await storageService.getTokenExpiry();
    user = await storageService.getUser();
    initialized = true;
    notifyListeners();
  }

  Future<void> login({
    required String email,
    required String password,
  }) async {
    isLoading = true;
    notifyListeners();

    try {
      final LoginResponse response = await authService.login(
        email: email,
        password: password,
      );

      user = response.user;
      token = response.token;
      role = response.role;
      tokenExpiryAt = response.tokenExpiresAt;
      secret = response.secret;
      otpauthUrl = response.otpauthUrl;
      note = response.note;

      await storageService.saveSession(
        token: response.token,
        user: response.user,
        role: response.role,
        tokenExpiry: response.tokenExpiresAt,
      );
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void clearTemporarySecrets() {
    secret = null;
    otpauthUrl = null;
    note = null;
    notifyListeners();
  }

  Future<void> logout() async {
    final currentToken = token;
    if (currentToken == null) return;

    isLoading = true;
    notifyListeners();

    try {
      await authService.logout(currentToken);
    } finally {
      await storageService.clearSession();
      user = null;
      token = null;
      role = null;
      tokenExpiryAt = null;
      secret = null;
      otpauthUrl = null;
      note = null;
      isLoading = false;
      notifyListeners();
    }
  }
}
