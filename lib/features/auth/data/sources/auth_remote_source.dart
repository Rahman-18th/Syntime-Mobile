import '../../../../core/network/api_client.dart';
import '../models/auth_user_model.dart';

class AuthRemoteSource {
  final ApiClient apiClient;

  const AuthRemoteSource({
    this.apiClient = const ApiClient(),
  });

  Future<AuthUserModel> login({
    required String email,
    required String password,
  }) async {
    final body = await apiClient.post(
      '/auth/login',
      requiresAuth: false,
      redirectOnUnauthorized: false,
      expectedStatusCodes: const [200],
      defaultErrorMessage: 'Login failed',
      body: {
        'email': email,
        'password': password,
      },
    );

    final data = body['data'] as Map<String, dynamic>?;
    if (data == null) {
      throw const ApiException('Invalid login response from server.');
    }

    return AuthUserModel.fromJson(data);
  }

  Future<void> validateSession() async {
    await apiClient.get(
      '/auth/me',
      redirectOnUnauthorized: false,
      defaultErrorMessage: 'Session validation failed',
    );
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    await apiClient.patch(
      '/auth/change-password',
      redirectOnUnauthorized: true,
      defaultErrorMessage: 'Failed to change password',
      body: {
        'currentPassword': currentPassword,
        'newPassword': newPassword,
      },
    );
  }

  Future<String> requestPasswordResetOtp({
    required String email,
  }) async {
    final body = await apiClient.post(
      '/auth/forgot-password',
      requiresAuth: false,
      redirectOnUnauthorized: false,
      expectedStatusCodes: const [200],
      defaultErrorMessage: 'Failed to send verification code',
      body: {
        'email': email,
      },
    );

    return body['message']?.toString() ??
        'Verification code sent if the account exists.';
  }

  Future<String> verifyPasswordResetOtp({
    required String email,
    required String otp,
  }) async {
    final body = await apiClient.post(
      '/auth/verify-otp',
      requiresAuth: false,
      redirectOnUnauthorized: false,
      expectedStatusCodes: const [200],
      defaultErrorMessage: 'Invalid or expired verification code',
      body: {
        'email': email,
        'otp': otp,
      },
    );

    final data = body['data'] as Map<String, dynamic>?;
    final resetToken = data?['resetToken']?.toString();
    if (resetToken == null || resetToken.isEmpty) {
      throw const ApiException('Invalid verification response from server.');
    }

    return resetToken;
  }

  Future<void> resetPassword({
    required String resetToken,
    required String newPassword,
  }) async {
    await apiClient.post(
      '/auth/reset-password',
      requiresAuth: false,
      redirectOnUnauthorized: false,
      expectedStatusCodes: const [200],
      defaultErrorMessage: 'Failed to reset password',
      body: {
        'resetToken': resetToken,
        'newPassword': newPassword,
      },
    );
  }
}