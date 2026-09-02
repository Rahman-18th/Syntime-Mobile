class AuthUserModel {
  final String id;
  final String? employeeId;
  final String email;
  final List<String> roles;
  final String token;

  final String? employeeNumber;
  final String? firstName;
  final String? lastName;

  const AuthUserModel({
    required this.id,
    required this.employeeId,
    required this.email,
    required this.roles,
    required this.token,
    this.employeeNumber,
    this.firstName,
    this.lastName,
  });

  String get fullName {
    return [
      firstName,
      lastName,
    ]
        .where(
          (value) =>
      value != null &&
          value!.trim().isNotEmpty,
    )
        .join(' ');
  }

  factory AuthUserModel.fromJson(
      Map<String, dynamic> json,
      ) {
    final user =
    json['user'] as Map<String, dynamic>;

    final employee =
    user['employee']
    as Map<String, dynamic>?;

    return AuthUserModel(
      id: user['id'].toString(),

      employeeId:
      user['employeeId']
          ?.toString(),

      email:
      user['email']?.toString() ?? '',

      roles:
      (user['roles'] as List<dynamic>? ?? [])
          .map((role) => role.toString())
          .toList(),

      token:
      json['token']?.toString() ?? '',

      employeeNumber:
      employee?['employeeNumber']
          ?.toString(),

      firstName:
      employee?['firstName']
          ?.toString(),

      lastName:
      employee?['lastName']
          ?.toString(),
    );
  }
}