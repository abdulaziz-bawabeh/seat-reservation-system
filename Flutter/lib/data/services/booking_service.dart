import '../../core/network/api_client.dart';
import '../models/booking_model.dart';
import '../models/booking_seat_model.dart';

class BookingService {
  final ApiClient _apiClient = ApiClient();

  Future<List<BookingModel>> getMyBookings(
    String token, {
    String? status,
  }) async {
    final response = await _apiClient.get(
      '/user/bookings',
      token: token,
      queryParameters: {'status': status},
    );

    final list = (response['bookings'] as List<dynamic>? ?? const []);

    return list
        .whereType<Map<String, dynamic>>()
        .map(BookingModel.fromJson)
        .toList();
  }

  Future<BookingModel> createBooking({
    required String token,
    required int eventId,
    required List<int> seatIds,
    required String pin,
    String? cardHolderName,
    String? cardNumber,
    String? brand,
    int? expMonth,
    int? expYear,
  }) async {
    final response = await _apiClient.post(
      '/user/bookings',
      token: token,
      body: {
        'event_id': eventId,
        'seat_ids': seatIds,
        'pin': pin,
        'card_holder_name': cardHolderName,
        'card_number': cardNumber,
        'brand': brand,
        'exp_month': expMonth,
        'exp_year': expYear,
      },
    );

    return BookingModel.fromJson(response['booking'] as Map<String, dynamic>);
  }

  Future<List<BookingSeatModel>> getBookingSeats(
    String token,
    int bookingId,
  ) async {
    final response = await _apiClient.get(
      '/user/bookings/$bookingId/seats',
      token: token,
    );

    final list = (response['seats'] as List<dynamic>? ?? const []);

    return list
        .whereType<Map<String, dynamic>>()
        .map(BookingSeatModel.fromJson)
        .toList();
  }

  Future<BookingModel> cancelSeats({
    required String token,
    required int bookingId,
    required List<int> seatIds,
  }) async {
    final response = await _apiClient.patch(
      '/user/bookings/$bookingId/cancel-seats',
      token: token,
      body: {
        'seat_ids': seatIds,
      },
    );

    return BookingModel.fromJson(response['booking'] as Map<String, dynamic>);
  }
}