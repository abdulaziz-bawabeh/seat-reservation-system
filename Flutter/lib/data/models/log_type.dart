enum LogType {
  events,
  bookings,
  logins,
}

extension LogTypeX on LogType {
  String get label {
    switch (this) {
      case LogType.events:
        return 'سجلات الأحداث';
      case LogType.bookings:
        return 'سجلات الحجوزات';
      case LogType.logins:
        return 'سجلات تسجيل الدخول';
    }
  }

  String get path {
    switch (this) {
      case LogType.events:
        return '/admin/logs/events';
      case LogType.bookings:
        return '/admin/logs/bookings';
      case LogType.logins:
        return '/admin/logs/logins';
    }
  }
}
