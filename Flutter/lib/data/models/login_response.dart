import 'auth_user.dart';

class LoginResponse {
  final AuthUser user;
  final String token;
  final String role;
  final bool twoFactorEnabled;
  final String? tokenExpiresAt;
  final String? secret;
  final String? otpauthUrl;
  final String? note;

  const LoginResponse({
    required this.user,
    required this.token,
    required this.role,
    required this.twoFactorEnabled,
    this.tokenExpiresAt,
    this.secret,
    this.otpauthUrl,
    this.note,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      user: AuthUser.fromJson(json['user'] as Map<String, dynamic>),
      token: (json['token'] ?? '').toString(),
      role: (json['role'] ?? 'user').toString(),
      twoFactorEnabled: json['two_factor_enabled'] == true,
      tokenExpiresAt: json['token_expires_at']?.toString(),
      secret: json['secret']?.toString(),
      otpauthUrl: json['otpauth_url']?.toString(),
      note: json['note']?.toString(),
    );
  }
}
