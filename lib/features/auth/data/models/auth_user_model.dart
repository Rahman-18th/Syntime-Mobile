class AuthUserModel {
  final String id;
  final String name;
  final String email;
  final String company;
  final String token;

  const AuthUserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.company,
    required this.token,
  });
}