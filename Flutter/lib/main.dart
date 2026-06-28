import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'data/services/auth_service.dart';
import 'data/services/storage_service.dart';
import 'providers/auth_provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final storageService = StorageService();
  final authService = AuthService(storageService);

  runApp(
    ChangeNotifierProvider(
      create: (_) => AuthProvider(
        authService: authService,
        storageService: storageService,
      ),
      child: const VeneziaApp(),
    ),
  );
}
