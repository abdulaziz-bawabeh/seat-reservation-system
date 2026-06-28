import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

String eventStatusLabel(String status) {
  switch (status) {
    case 'active':
      return 'نشط';
    case 'registration_closed':
      return 'التسجيل مغلق';
    case 'ended':
      return 'منتهٍ';
    case 'cancelled':
      return 'ملغي';
    default:
      return status;
  }
}

String bookingStatusLabel(String status) {
  switch (status) {
    case 'pending':
      return 'قيد الانتظار';
    case 'booked':
      return 'محجوز';
    case 'cancelled':
      return 'ملغي';
    default:
      return status;
  }
}

String logActionLabel(String action) {
  switch (action) {
    case 'created':
      return 'إنشاء';
    case 'updated':
      return 'تحديث';
    case 'deleted':
      return 'حذف';
    case 'registration_closed':
      return 'إغلاق التسجيل';
    case 'ended':
      return 'انتهاء';
    case 'cancelled':
      return 'إلغاء';
    case 'booking_created':
      return 'إنشاء حجز';
    case 'booking_confirmed':
      return 'تأكيد حجز';
    case 'booking_seats_cancelled':
      return 'سحب بعض المقاعد';
    case 'booking_cancelled':
      return 'إلغاء الحجز';
    case 'payment_success':
      return 'دفع ناجح';
    case 'payment_failed':
      return 'دفع فاشل';
    case 'login_success':
      return 'دخول ناجح';
    case 'login_failed':
      return 'دخول فاشل';
    case 'logout':
      return 'تسجيل خروج';
    case 'two_factor_success':
      return 'OTP ناجح';
    case 'two_factor_failed':
      return 'OTP فاشل';
    default:
      return action;
  }
}

Color statusColor(String status) {
  switch (status) {
    case 'active':
    case 'booked':
    case 'login_success':
    case 'payment_success':
      return AppColors.success;

    case 'registration_closed':
    case 'ended':
    case 'booking_seats_cancelled':
      return AppColors.warning;

    case 'cancelled':
    case 'login_failed':
    case 'payment_failed':
    case 'booking_cancelled':
    case 'two_factor_failed':
      return AppColors.danger;

    default:
      return AppColors.info;
  }
}