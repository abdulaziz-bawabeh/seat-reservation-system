import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../core/routing/app_router.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/animated_gradient_background.dart';
import '../../widgets/brand_logo.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _navigated = false;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    if (auth.initialized && !_navigated) {
      _navigated = true;
      unawaited(
        Future<void>.delayed(const Duration(milliseconds: 1600), () {
          if (!mounted) return;

          Navigator.pushReplacementNamed(
            context,
            auth.isLoggedIn
                ? (auth.isAdmin ? AppRouter.adminShell : AppRouter.userShell)
                : AppRouter.login,
          );
        }),
      );
    }

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: AnimatedGradientBackground(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  height: 118,
                  width: 118,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(34),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.white.withOpacity(0.35),
                        blurRadius: 30,
                        spreadRadius: 8,
                      ),
                    ],
                  ),
                  child: const BrandLogo(
                    size: 118,
                    showText: false,
                  ),
                )
                    .animate()
                    .fade(duration: 500.ms)
                    .scale(begin: const Offset(0.82, 0.82), end: const Offset(1, 1)),
                const SizedBox(height: 20),
                Text(
                  'Venezia',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                ).animate().fade(delay: 250.ms).slideY(begin: 0.15, end: 0),
                const SizedBox(height: 10),
                Text(
                  'احجز مقعدك بأناقة... وادخل الحدث بثقة',
                  style: Theme.of(context).textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ).animate().fade(delay: 350.ms),
                const SizedBox(height: 28),
                const SizedBox(
                  height: 26,
                  width: 26,
                  child: CircularProgressIndicator(strokeWidth: 2.6),
                ).animate().fade(delay: 550.ms),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
