import 'package:flutter/material.dart';

import '../../data/models/log_type.dart';
import '../../screens/admin/admin_booking_seats_screen.dart';
import '../../screens/admin/admin_event_participants_screen.dart';
import '../../screens/admin/admin_participant_events_screen.dart';
import '../../screens/admin/admin_shell_screen.dart';
import '../../screens/admin/logs_list_screen.dart';
import '../../screens/auth/forgot_password_screen.dart';
import '../../screens/auth/login_screen.dart';
import '../../screens/auth/register_screen.dart';
import '../../screens/auth/reset_password_screen.dart';
import '../../screens/splash/splash_screen.dart';
import '../../screens/user/event_details_screen.dart';
import '../../screens/user/user_shell_screen.dart';

class AppRouter {
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String resetPassword = '/reset-password';
  static const String userShell = '/user-shell';
  static const String adminShell = '/admin-shell';
  static const String eventDetails = '/event-details';
  static const String logsList = '/admin-logs-list';

  static const String adminParticipantEvents = '/admin-participant-events';
  static const String adminEventParticipants = '/admin-event-participants';
  static const String adminBookingSeats = '/admin-booking-seats';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return _material(const SplashScreen(), settings);

      case login:
        return _material(const LoginScreen(), settings);

      case register:
        return _material(const RegisterScreen(), settings);

      case forgotPassword:
        return _material(const ForgotPasswordScreen(), settings);

      case resetPassword:
        final email = settings.arguments as String?;
        return _material(
          ResetPasswordScreen(initialEmail: email),
          settings,
        );

      case userShell:
        return _material(const UserShellScreen(), settings);

      case adminShell:
        return _material(const AdminShellScreen(), settings);

      case eventDetails:
        final args = settings.arguments;

        if (args is int) {
          return _material(
            EventDetailsScreen(eventId: args),
            settings,
          );
        }

        if (args is Map<String, dynamic> && args['eventId'] is int) {
          return _material(
            EventDetailsScreen(eventId: args['eventId'] as int),
            settings,
          );
        }

        return _material(
          const Scaffold(
            body: Center(
              child: Text('لم يتم إرسال رقم الحدث بشكل صحيح'),
            ),
          ),
          settings,
        );

      case logsList:
        final args = settings.arguments;

        if (args is LogType) {
          return _material(
            LogsListScreen(type: args),
            settings,
          );
        }

        if (args is Map<String, dynamic> && args['type'] is LogType) {
          return _material(
            LogsListScreen(type: args['type'] as LogType),
            settings,
          );
        }

        return _material(
          const Scaffold(
            body: Center(
              child: Text('نوع السجل غير موجود أو غير صحيح'),
            ),
          ),
          settings,
        );

      case adminParticipantEvents:
        return _material(const AdminParticipantEventsScreen(), settings);

      case adminEventParticipants:
        final args = settings.arguments;
        if (args is int) {
          return _material(
            AdminEventParticipantsScreen(eventId: args),
            settings,
          );
        }

        if (args is Map<String, dynamic> && args['eventId'] is int) {
          return _material(
            AdminEventParticipantsScreen(eventId: args['eventId'] as int),
            settings,
          );
        }

        return _material(
          const Scaffold(
            body: Center(
              child: Text('رقم الفعالية غير صحيح'),
            ),
          ),
          settings,
        );

      case adminBookingSeats:
        final args = settings.arguments;
        if (args is int) {
          return _material(
            AdminBookingSeatsScreen(bookingId: args),
            settings,
          );
        }

        if (args is Map<String, dynamic> && args['bookingId'] is int) {
          return _material(
            AdminBookingSeatsScreen(bookingId: args['bookingId'] as int),
            settings,
          );
        }

        return _material(
          const Scaffold(
            body: Center(
              child: Text('رقم الحجز غير صحيح'),
            ),
          ),
          settings,
        );

      default:
        return _material(
          const Scaffold(
            body: Center(
              child: Text('الصفحة غير موجودة'),
            ),
          ),
          settings,
        );
    }
  }

  static PageRouteBuilder<dynamic> _material(
    Widget child,
    RouteSettings settings,
  ) {
    return PageRouteBuilder(
      settings: settings,
      transitionDuration: const Duration(milliseconds: 480),
      reverseTransitionDuration: const Duration(milliseconds: 320),
      pageBuilder: (_, animation, __) => FadeTransition(
        opacity: animation,
        child: child,
      ),
      transitionsBuilder: (_, animation, __, page) {
        final offsetAnimation = Tween<Offset>(
          begin: const Offset(0.05, 0.02),
          end: Offset.zero,
        ).animate(
          CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          ),
        );

        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: offsetAnimation,
            child: page,
          ),
        );
      },
    );
  }
}