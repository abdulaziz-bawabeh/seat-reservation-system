import '../../core/network/api_client.dart';
import '../models/admin_booking_seats_bundle.dart';
import '../models/admin_events_bundle.dart';
import '../models/booking_model.dart';
import '../models/booking_seat_model.dart';
import '../models/event_model.dart';
import '../models/event_participants_bundle.dart';
import '../models/log_entry.dart';
import '../models/log_type.dart';

class AdminService {
  final ApiClient _apiClient = ApiClient();

  Future<AdminEventsBundle> getEvents(
    String token, {
    String? status,
  }) async {
    final response = await _apiClient.get(
      '/admin/events',
      token: token,
      queryParameters: {'status': status},
    );

    final events = (response['events'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(EventModel.fromJson)
        .toList();

    final summaryJson = response['summary'] as Map<String, dynamic>? ?? {};
    final summary = <String, int>{
      'active': int.tryParse('${summaryJson['active']}') ?? 0,
      'registration_closed':
          int.tryParse('${summaryJson['registration_closed']}') ?? 0,
      'ended': int.tryParse('${summaryJson['ended']}') ?? 0,
      'cancelled': int.tryParse('${summaryJson['cancelled']}') ?? 0,
    };

    return AdminEventsBundle(
      summary: summary,
      events: events,
      filterStatus: response['filter_status']?.toString(),
    );
  }

  Future<EventModel> createEvent(
    String token, {
    required Map<String, dynamic> body,
  }) async {
    final response =
        await _apiClient.post('/admin/events', token: token, body: body);
    return EventModel.fromJson(response['event'] as Map<String, dynamic>);
  }

  Future<void> cancelEvent(String token, int eventId) async {
    await _apiClient.patch('/admin/events/$eventId/cancel', token: token);
  }

  Future<List<LogEntry>> getLogs(
    String token,
    LogType type, {
    Map<String, dynamic>? filters,
  }) async {
    final response = await _apiClient.get(
      type.path,
      token: token,
      queryParameters: filters,
    );

    final list = (response['logs'] as List<dynamic>? ?? const []);
    return list
        .whereType<Map<String, dynamic>>()
        .map(LogEntry.fromJson)
        .toList();
  }

  Future<List<EventModel>> getParticipantEvents(String token) async {
    final response = await _apiClient.get(
      '/admin/events/participants-index',
      token: token,
    );

    final list = (response['events'] as List<dynamic>? ?? const []);
    return list
        .whereType<Map<String, dynamic>>()
        .map(EventModel.fromJson)
        .toList();
  }

  Future<EventParticipantsBundle> getEventParticipants(
    String token,
    int eventId,
  ) async {
    final response = await _apiClient.get(
      '/admin/events/$eventId/participants',
      token: token,
    );

    final participants = (response['participants'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(BookingModel.fromJson)
        .toList();

    return EventParticipantsBundle(
      event: EventModel.fromJson(response['event'] as Map<String, dynamic>),
      participants: participants,
    );
  }

  Future<AdminBookingSeatsBundle> getBookingSeatsForAdmin(
    String token,
    int bookingId,
  ) async {
    final response = await _apiClient.get(
      '/admin/bookings/$bookingId/seats',
      token: token,
    );

    final seats = (response['seats'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(BookingSeatModel.fromJson)
        .toList();

    return AdminBookingSeatsBundle(
      booking: BookingModel.fromJson(response['booking'] as Map<String, dynamic>),
      seats: seats,
    );
  }
}