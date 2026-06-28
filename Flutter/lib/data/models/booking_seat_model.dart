import 'seat_model.dart';

class BookingSeatModel {
  final int id;
  final int? bookingId;
  final int? seatId;
  final String status;
  final DateTime? cancelledAt;
  final SeatModel? seat;

  const BookingSeatModel({
    required this.id,
    this.bookingId,
    this.seatId,
    required this.status,
    this.cancelledAt,
    this.seat,
  });

  String get seatNumber => seat?.seatNumber ?? '-';

  bool get isBooked => status == 'booked';

  factory BookingSeatModel.fromJson(Map<String, dynamic> json) {
    final seatJson = json['seat'] as Map<String, dynamic>?;

    return BookingSeatModel(
      id: json['id'] is int ? json['id'] as int : int.parse('${json['id']}'),
      bookingId: json['booking_id'] is int
          ? json['booking_id'] as int
          : int.tryParse('${json['booking_id']}'),
      seatId: json['seat_id'] is int
          ? json['seat_id'] as int
          : int.tryParse('${json['seat_id']}'),
      status: (json['status'] ?? 'booked').toString(),
      cancelledAt: DateTime.tryParse('${json['cancelled_at']}'),
      seat: seatJson == null ? null : SeatModel.fromJson(seatJson),
    );
  }
}