class AuthUser {
  final int? id;
  final String fullName;
  final String email;
  final String? phoneNumber;
  final String role;
  final String status;
  final bool twoFactorEnabled;

  const AuthUser({
    this.id,
    required this.fullName,
    required this.email,
    this.phoneNumber,
    required this.role,
    required this.status,
    required this.twoFactorEnabled,
  });

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      id: json['id'] is int ? json['id'] as int : int.tryParse('${json['id']}'),
      fullName: (json['full_name'] ?? json['fullName'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      phoneNumber: json['phone_number']?.toString(),
      role: (json['role'] ?? 'user').toString(),
      status: (json['status'] ?? 'active').toString(),
      twoFactorEnabled: json['two_factor_enabled'] == true ||
          json['two_factor_enabled'].toString() == '1',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'full_name': fullName,
      'email': email,
      'phone_number': phoneNumber,
      'role': role,
      'status': status,
      'two_factor_enabled': twoFactorEnabled,
    };
  }

  AuthUser copyWith({
    int? id,
    String? fullName,
    String? email,
    String? phoneNumber,
    String? role,
    String? status,
    bool? twoFactorEnabled,
  }) {
    return AuthUser(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      role: role ?? this.role,
      status: status ?? this.status,
      twoFactorEnabled: twoFactorEnabled ?? this.twoFactorEnabled,
    );
  }
}
