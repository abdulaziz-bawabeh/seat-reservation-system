import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/routing/app_router.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/brand_logo.dart';
import 'bookings_screen.dart';
import 'cancelled_events_screen.dart';
import 'events_screen.dart';
import 'my_cancelled_events_screen.dart';
import 'settings_screen.dart';

class UserShellScreen extends StatefulWidget {
  const UserShellScreen({super.key});

  @override
  State<UserShellScreen> createState() => _UserShellScreenState();
}

class _UserShellScreenState extends State<UserShellScreen> {
  int _currentIndex = 0;

  final _pages = const [
    BookingsScreen(),
    EventsScreen(),
    CancelledEventsScreen(),
    MyCancelledEventsScreen(),
    SettingsScreen(),
  ];

  final _titles = const [
    'حجوزاتي',
    'الأحداث المتاحة',
    'الأحداث الملغاة من الإدارة',
    'أحداثي الملغاة',
    'الإعدادات',
  ];

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    if (!auth.initialized) {
      return const Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          body: Center(
            child: CircularProgressIndicator(),
          ),
        ),
      );
    }

    if (!auth.isLoggedIn || auth.token == null || auth.token!.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        Navigator.pushNamedAndRemoveUntil(
          context,
          AppRouter.login,
          (_) => false,
        );
      });

      return const Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          body: Center(
            child: CircularProgressIndicator(),
          ),
        ),
      );
    }

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        extendBody: true,
        appBar: AppBar(
          title: Row(
            children: [
              const BrandLogo(size: 38),
              const SizedBox(width: 12),
              Text(
                _titles[_currentIndex],
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
              ),
            ],
          ),
        ),
        body: IndexedStack(
          index: _currentIndex,
          children: _pages,
        ),
        bottomNavigationBar: SafeArea(
          minimum: const EdgeInsets.fromLTRB(14, 0, 14, 10),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.96),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: AppColors.border),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              children: List.generate(_titles.length, (index) {
                final selected = index == _currentIndex;
                final items = const [
                  Icons.confirmation_number_rounded,
                  Icons.event_available_rounded,
                  Icons.event_busy_rounded,
                  Icons.history_toggle_off_rounded,
                  Icons.settings_rounded,
                ];

                return Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _currentIndex = index),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 260),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        gradient: selected ? AppColors.primaryGradient : null,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            items[index],
                            color: selected
                                ? Colors.white
                                : AppColors.textSecondary,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _shortLabel(index),
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: selected
                                      ? Colors.white
                                      : AppColors.textSecondary,
                                ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          ).animate().fade().slideY(begin: 0.3, end: 0),
        ),
      ),
    );
  }

  String _shortLabel(int index) {
    switch (index) {
      case 0:
        return 'حجوزاتي';
      case 1:
        return 'متاحة';
      case 2:
        return 'ملغاة';
      case 3:
        return 'ألغيتها';
      default:
        return 'الإعدادات';
    }
  }
}