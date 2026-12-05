import '../models/auth_user_model.dart';
import '../sources/auth_local_source.dart';
import '../sources/auth_remote_source.dart';

class AuthRepository {
  final AuthRemoteSource remoteSource;
  final AuthLocalSource localSource;

  const AuthRepository({
    this.remoteSource =
    const AuthRemoteSource(),
    this.localSource =
    const AuthLocalSource(),
  });

  Future<AuthUserModel> login({
    required String email,
    required String password,
  }) async {
    final user =
    await remoteSource.login(
      email: email,
      password: password,
    );

    await localSource.saveSession(
      token: user.token,
      userId: user.id,
      employeeId: user.employeeId,
    );

    return user;
  }

  Future<String?> getToken() {
    return localSource.getToken();
  }

  Future<bool> hasSession() {
    return localSource.hasSession();
  }

  Future<bool> validateSession() async {
    final hasToken = await localSource.hasSession();
    if (!hasToken) {
      return false;
    }

    await remoteSource.validateSession();
    return true;
  }

  Future<void> logout() {
    return localSource.clearSession();
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) {
    return remoteSource.changePassword(
      currentPassword: currentPassword,
      newPassword: newPassword,
    );
  }

  Future<String> requestPasswordResetOtp({
    required String email,
  }) {
    return remoteSource.requestPasswordResetOtp(
      email: email,
    );
  }

  Future<String> verifyPasswordResetOtp({
    required String email,
    required String otp,
  }) {
    return remoteSource.verifyPasswordResetOtp(
      email: email,
      otp: otp,
    );
  }

  Future<void> resetPassword({
    required String resetToken,
    required String newPassword,
  }) {
    return remoteSource.resetPassword(
      resetToken: resetToken,
      newPassword: newPassword,
    );
  }
}