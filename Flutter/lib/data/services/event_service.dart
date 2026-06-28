import '../../core/network/api_client.dart';
import '../models/event_model.dart';

class EventService {
  final ApiClient _apiClient = ApiClient();

  Future<List<EventModel>> getAvailableEvents(String token) async {
    final response = await _apiClient.get('/user/events/available', token: token);
    final list = (response['events'] as List<dynamic>? ?? const []);
    return list
        .whereType<Map<String, dynamic>>()
        .map(EventModel.fromJson)
        .toList();
  }

  Future<List<EventModel>> getCancelledEvents(String token) async {
    final response =
        await _apiClient.get('/user/events/cancelled', token: token);
    final list = (response['events'] as List<dynamic>? ?? const []);
    return list
        .whereType<Map<String, dynamic>>()
        .map(EventModel.fromJson)
        .toList();
  }

  Future<List<EventModel>> getMyCancelledEvents(String token) async {
    final response =
        await _apiClient.get('/user/events/my-cancelled', token: token);
    final list = (response['events'] as List<dynamic>? ?? const []);
    return list
        .whereType<Map<String, dynamic>>()
        .map(EventModel.fromJson)
        .toList();
  }

  Future<EventModel> getEventDetails(String token, int eventId) async {
    final response =
        await _apiClient.get('/user/events/$eventId', token: token);
    return EventModel.fromJson(response['event'] as Map<String, dynamic>);
  }
}
