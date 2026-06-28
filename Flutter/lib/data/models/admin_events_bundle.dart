import 'event_model.dart';

class AdminEventsBundle {
  final Map<String, int> summary;
  final List<EventModel> events;
  final String? filterStatus;

  const AdminEventsBundle({
    required this.summary,
    required this.events,
    required this.filterStatus,
  });
}
