import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthLocalSource {
  static const _tokenKey = 'auth_token';
  static const _employeeIdKey = 'employee_id';
  static const _userIdKey = 'user_id';

  final FlutterSecureStorage storage;

  const AuthLocalSource({
    this.storage = const FlutterSecureStorage(),
  });

  Future<void> saveSession({
    required String token,
    required String userId,
    String? employeeId,
  }) async {
    await storage.write(
      key: _tokenKey,
      value: token,
    );

    await storage.write(
      key: _userIdKey,
      value: userId,
    );

    if (employeeId != null) {
      await storage.write(
        key: _employeeIdKey,
        value: employeeId,
      );
    }
  }

  Future<String?> getToken() {
    return storage.read(
      key: _tokenKey,
    );
  }

  Future<String?> getUserId() {
    return storage.read(
      key: _userIdKey,
    );
  }

  Future<String?> getEmployeeId() {
    return storage.read(
      key: _employeeIdKey,
    );
  }

  Future<bool> hasSession() async {
    final token = await getToken();

    return token != null &&
        token.isNotEmpty;
  }

  Future<void> clearSession() async {
    await storage.delete(
      key: _tokenKey,
    );

    await storage.delete(
      key: _userIdKey,
    );

    await storage.delete(
      key: _employeeIdKey,
    );
  }
}