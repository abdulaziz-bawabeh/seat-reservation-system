class LogEntry {
  final int id;
  final String action;
  final String? description;
  final Map<String, dynamic>? oldValues;
  final Map<String, dynamic>? newValues;
  final List<String> editedColumns;
  final DateTime? createdAt;
  final String? eventTitle;
  final String? performerName;
  final String? userName;
  final String? emailAttempted;
  final String? bookingStatus;

  const LogEntry({
    required this.id,
    required this.action,
    required this.description,
    required this.oldValues,
    required this.newValues,
    required this.editedColumns,
    required this.createdAt,
    required this.eventTitle,
    required this.performerName,
    required this.userName,
    required this.emailAttempted,
    required this.bookingStatus,
  });

  factory LogEntry.fromJson(Map<String, dynamic> json) {
    final edited = json['edited_columns'];
    final event = json['event'] as Map<String, dynamic>?;
    final performer = json['performer'] as Map<String, dynamic>?;
    final user = json['user'] as Map<String, dynamic>?;
    final booking = json['booking'] as Map<String, dynamic>?;

    return LogEntry(
      id: json['id'] is int ? json['id'] as int : int.parse('${json['id']}'),
      action: (json['action'] ?? '').toString(),
      description: json['description']?.toString(),
      oldValues: json['old_values'] is Map<String, dynamic>
          ? json['old_values'] as Map<String, dynamic>
          : null,
      newValues: json['new_values'] is Map<String, dynamic>
          ? json['new_values'] as Map<String, dynamic>
          : null,
      editedColumns: edited is List
          ? edited.map((e) => e.toString()).toList()
          : const [],
      createdAt: DateTime.tryParse('${json['created_at']}'),
      eventTitle: event?['title']?.toString(),
      performerName: performer?['full_name']?.toString(),
      userName: user?['full_name']?.toString(),
      emailAttempted: json['email_attempted']?.toString(),
      bookingStatus: booking?['status']?.toString(),
    );
  }
}
