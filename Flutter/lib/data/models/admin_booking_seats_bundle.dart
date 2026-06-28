import 'booking_model.dart';
import 'booking_seat_model.dart';

class AdminBookingSeatsBundle {
  final BookingModel booking;
  final List<BookingSeatModel> seats;

  const AdminBookingSeatsBundle({
    required this.booking,
    required this.seats,
  });
}