import '../models/auth_user_model.dart';

class AuthDummySource {
  const AuthDummySource();

  AuthUserModel? login({
    required String email,
    required String password,
  }) {
    if (email == 'agus@iseeyou.id' && password == 'password') {
      return const AuthUserModel(
        id: 'EMP-2026001',
        name: 'Agus Prasetyo',
        email: 'agus@iseeyou.id',
        company: 'PT Syntime Demo',
        token: 'dummy-token-syntime',
      );
    }

    return null;
  }
}