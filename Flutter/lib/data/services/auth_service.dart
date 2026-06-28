import '../../core/network/api_client.dart';
import '../models/login_response.dart';
import 'storage_service.dart';

class AuthService {
  final ApiClient _apiClient = ApiClient();
  final StorageService storageService;

  AuthService(this.storageService);

  Future<void> register({
    required String fullName,
    required String email,
    required String phoneNumber,
    required String password,
    required String passwordConfirmation,
  }) async {
    await _apiClient.post(
      '/register',
      body: {
        'full_name': fullName,
        'email': email,
        'phone_number': phoneNumber,
        'password': password,
        'password_confirmation': passwordConfirmation,
      },
    );
  }

  Future<LoginResponse> login({
    required String email,
    required String password,
  }) async {
    final response = await _apiClient.post(
      '/login',
      body: {
        'email': email,
        'password': password,
      },
    );

    return LoginResponse.fromJson(response as Map<String, dynamic>);
  }

  Future<void> forgotPassword({required String email}) async {
    await _apiClient.post(
      '/forgot-password',
      body: {'email': email},
    );
  }

  Future<void> resetPassword({
    required String email,
    required String otp,
    required String password,
    required String passwordConfirmation,
  }) async {
    await _apiClient.post(
      '/reset-password',
      body: {
        'email': email,
        'otp': otp,
        'password': password,
        'password_confirmation': passwordConfirmation,
      },
    );
  }

  Future<void> logout(String token) async {
    await _apiClient.post('/logout', token: token);
  }

  Future<void> changePassword({
    required String token,
    required String currentPassword,
    required String newPassword,
    required String newPasswordConfirmation,
  }) async {
    await _apiClient.post(
      '/user/change-password',
      token: token,
      body: {
        'current_password': currentPassword,
        'password': newPassword,
        'password_confirmation': newPasswordConfirmation,
      },
    );
  }
}