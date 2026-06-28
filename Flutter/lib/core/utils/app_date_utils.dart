import 'package:intl/intl.dart';

class AppDateUtils {
  static final DateFormat _fullFormat = DateFormat('yyyy/MM/dd - hh:mm a');
  static final DateFormat _dateFormat = DateFormat('yyyy/MM/dd');
  static final DateFormat _timeFormat = DateFormat('hh:mm a');

  static String full(DateTime? dateTime) {
    if (dateTime == null) return '-';
    return _fullFormat.format(dateTime);
  }

  static String date(DateTime? dateTime) {
    if (dateTime == null) return '-';
    return _dateFormat.format(dateTime);
  }

  static String time(DateTime? dateTime) {
    if (dateTime == null) return '-';
    return _timeFormat.format(dateTime);
  }

  static String range(DateTime? start, DateTime? end) {
    if (start == null && end == null) return '-';
    return '${full(start)}  →  ${full(end)}';
  }
}
