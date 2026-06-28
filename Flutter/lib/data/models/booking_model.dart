import 'auth_user.dart';
import 'booking_seat_model.dart';
import 'event_model.dart';
import 'payment_model.dart';

class BookingModel {
  final int id;
  final int? eventId;
  final int? userId;
  final String status;
  final int bookedSeatsCount;
  final DateTime? bookingDate;
  final DateTime? paymentDate;
  final int paidAmount;
  final EventModel? event;
  final PaymentModel? payment;
  final AuthUser? user;
  final List<BookingSeatModel> activeSeats;

  const BookingModel({
    required this.id,
    this.eventId,
    this.userId,
    required this.status,
    required this.bookedSeatsCount,
    required this.bookingDate,
    required this.paymentDate,
    required this.paidAmount,
    required this.event,
    required this.payment,
    required this.user,
    required this.activeSeats,
  });

  List<String> get activeSeatNumbers => activeSeats
      .map((e) => e.seatNumber)
      .where((e) => e.trim().isNotEmpty && e != '-')
      .toList();

  String get activeSeatNumbersLabel =>
      activeSeatNumbers.isEmpty ? '-' : activeSeatNumbers.join('، ');

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    final eventJson = json['event'] as Map<String, dynamic>?;
    final paymentJson = json['payment'] as Map<String, dynamic>?;
    final userJson = json['user'] as Map<String, dynamic>?;

    final activeSeatsJson =
        (json['active_booking_seats'] as List<dynamic>? ??
                json['booking_seats'] as List<dynamic>? ??
                const [])
            .whereType<Map<String, dynamic>>()
            .map(BookingSeatModel.fromJson)
            .where((e) => e.isBooked)
            .toList();

    return BookingModel(
      id: json['id'] is int ? json['id'] as int : int.parse('${json['id']}'),
      eventId: json['event_id'] is int
          ? json['event_id'] as int
          : int.tryParse('${json['event_id']}'),
      userId: json['user_id'] is int
          ? json['user_id'] as int
          : int.tryParse('${json['user_id']}'),
      status: (json['status'] ?? 'pending').toString(),
      bookedSeatsCount: json['booked_seats_count'] is int
          ? json['booked_seats_count'] as int
          : int.tryParse('${json['booked_seats_count']}') ?? 0,
      bookingDate: DateTime.tryParse('${json['booking_date']}'),
      paymentDate: DateTime.tryParse('${json['payment_date']}'),
      paidAmount: json['paid_amount'] is int
          ? json['paid_amount'] as int
          : int.tryParse('${json['paid_amount']}') ?? 0,
      event: eventJson == null ? null : EventModel.fromJson(eventJson),
      payment: paymentJson == null ? null : PaymentModel.fromJson(paymentJson),
      user: userJson == null ? null : AuthUser.fromJson(userJson),
      activeSeats: activeSeatsJson,
    );
  }
}