import 'seat_model.dart';

class EventModel {
  final int id;
  final String title;
  final String description;
  final String location;
  final DateTime? eventStartAt;
  final DateTime? eventEndAt;
  final DateTime? registrationDeadline;
  final int totalSeats;
  final int availableSeats;
  final int price;
  final String status;
  final List<SeatModel> seats;

  // للإدارة
  final int participantsCount;
  final int reservedSeatsCount;

  const EventModel({
    required this.id,
    required this.title,
    required this.description,
    required this.location,
    required this.eventStartAt,
    required this.eventEndAt,
    required this.registrationDeadline,
    required this.totalSeats,
    required this.availableSeats,
    required this.price,
    required this.status,
    required this.seats,
    this.participantsCount = 0,
    this.reservedSeatsCount = 0,
  });

  bool get isBookable =>
      status == 'active' && availableSeats > 0;

  factory EventModel.fromJson(Map<String, dynamic> json) {
    final seatsJson = (json['seats'] as List<dynamic>? ?? const []);

    return EventModel(
      id: json['id'] is int ? json['id'] as int : int.parse('${json['id']}'),
      title: (json['title'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      location: (json['location'] ?? '').toString(),
      eventStartAt: DateTime.tryParse('${json['event_start_at']}'),
      eventEndAt: DateTime.tryParse('${json['event_end_at']}'),
      registrationDeadline:
          DateTime.tryParse('${json['registration_deadline']}'),
      totalSeats: json['total_seats'] is int
          ? json['total_seats'] as int
          : int.tryParse('${json['total_seats']}') ?? 0,
      availableSeats: json['available_seats'] is int
          ? json['available_seats'] as int
          : int.tryParse('${json['available_seats']}') ?? 0,
      price: json['price'] is int
          ? json['price'] as int
          : int.tryParse('${json['price']}') ?? 0,
      status: (json['status'] ?? 'active').toString(),
      seats: seatsJson
          .whereType<Map<String, dynamic>>()
          .map(SeatModel.fromJson)
          .toList(),
      participantsCount: json['participants_count'] is int
          ? json['participants_count'] as int
          : int.tryParse('${json['participants_count']}') ?? 0,
      reservedSeatsCount: json['reserved_seats_count'] is int
          ? json['reserved_seats_count'] as int
          : int.tryParse('${json['reserved_seats_count']}') ?? 0,
    );
  }
}