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

  Future<void> logout() {
    return localSource.clearSession();
  }
}