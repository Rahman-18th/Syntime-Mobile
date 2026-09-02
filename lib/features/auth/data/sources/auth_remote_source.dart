import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/auth_user_model.dart';

class AuthRemoteSource {
  static const String baseUrl =
      'http://10.0.2.2:5000/api';

  const AuthRemoteSource();

  Future<AuthUserModel> login({
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse(
        '$baseUrl/auth/login',
      ),
      headers: {
        'Content-Type':
        'application/json',
      },
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    );

    final Map<String, dynamic> body =
    jsonDecode(response.body);

    if (response.statusCode != 200) {
      throw Exception(
        body['message'] ??
            'Login failed',
      );
    }

    final data =
    body['data']
    as Map<String, dynamic>;

    return AuthUserModel.fromJson(
      data,
    );
  }
}