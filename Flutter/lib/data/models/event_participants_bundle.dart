import 'booking_model.dart';
import 'event_model.dart';

class EventParticipantsBundle {
  final EventModel event;
  final List<BookingModel> participants;

  const EventParticipantsBundle({
    required this.event,
    required this.participants,
  });
}