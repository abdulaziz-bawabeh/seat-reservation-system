class SeatModel {
  final int id;
  final int? eventId;
  final String seatNumber;
  final String status;

  const SeatModel({
    required this.id,
    required this.eventId,
    required this.seatNumber,
    required this.status,
  });

  bool get isAvailable => status == 'available';

  factory SeatModel.fromJson(Map<String, dynamic> json) {
    return SeatModel(
      id: json['id'] is int ? json['id'] as int : int.parse('${json['id']}'),
      eventId: json['event_id'] is int
          ? json['event_id'] as int
          : int.tryParse('${json['event_id']}'),
      seatNumber: (json['seat_number'] ?? '').toString(),
      status: (json['status'] ?? 'available').toString(),
    );
  }
}
