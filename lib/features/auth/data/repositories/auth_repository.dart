import '../models/auth_user_model.dart';
import '../sources/auth_dummy_source.dart';

class AuthRepository {
  final AuthDummySource source;

  const AuthRepository({
    this.source = const AuthDummySource(),
  });

  AuthUserModel? login({
    required String email,
    required String password,
  }) {
    return source.login(
      email: email,
      password: password,
    );
  }
}