import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthLocalSource {
  static const _tokenKey = 'auth_token';
  static const _employeeIdKey = 'employee_id';
  static const _userIdKey = 'user_id';

  final FlutterSecureStorage storage;

  const AuthLocalSource({
    this.storage = const FlutterSecureStorage(),
  });

  Future<void> _safeDeleteAll() async {
    try {
      await storage.deleteAll();
    } catch (_) {}
  }

  Future<String?> _safeRead(String key) async {
    try {
      return await storage.read(key: key);
    } catch (_) {
      await _safeDeleteAll();
      return null;
    }
  }

  Future<void> saveSession({
    required String token,
    required String userId,
    String? employeeId,
  }) async {
    try {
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
    } catch (_) {
      await _safeDeleteAll();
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
  }

  Future<String?> getToken() {
    return _safeRead(_tokenKey);
  }

  Future<String?> getUserId() {
    return _safeRead(_userIdKey);
  }

  Future<String?> getEmployeeId() {
    return _safeRead(_employeeIdKey);
  }

  Future<bool> hasSession() async {
    final token = await getToken();

    return token != null &&
        token.isNotEmpty;
  }

  Future<void> clearSession() async {
    try {
      await storage.delete(
        key: _tokenKey,
      );

      await storage.delete(
        key: _userIdKey,
      );

      await storage.delete(
        key: _employeeIdKey,
      );
    } catch (_) {
      await _safeDeleteAll();
    }
  }
}