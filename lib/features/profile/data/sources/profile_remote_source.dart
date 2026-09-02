import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../auth/data/sources/auth_local_source.dart';
import '../models/profile_model.dart';

class ProfileRemoteSource {
  static const String baseUrl =
      'http://10.0.2.2:5000/api';

  final AuthLocalSource authLocalSource;

  const ProfileRemoteSource({
    this.authLocalSource =
    const AuthLocalSource(),
  });

  Future<ProfileModel> getProfile() async {
    final token =
    await authLocalSource.getToken();

    if (token == null || token.isEmpty) {
      throw Exception(
        'Authentication token not found',
      );
    }

    final response = await http.get(
      Uri.parse(
        '$baseUrl/profile/me',
      ),
      headers: {
        'Authorization':
        'Bearer $token',
        'Content-Type':
        'application/json',
      },
    );

    final Map<String, dynamic> body =
    jsonDecode(response.body);

    if (response.statusCode != 200) {
      throw Exception(
        body['message'] ??
            'Failed to load profile',
      );
    }

    final data =
    body['data']
    as Map<String, dynamic>;

    return ProfileModel.fromJson(data);
  }

  Future<ProfileModel> updateProfile({
    required String name,
    required String email,
    required String phone,
  }) async {
    final token =
    await authLocalSource.getToken();

    if (token == null || token.isEmpty) {
      throw Exception(
        'Authentication token not found',
      );
    }

    final response = await http.patch(
      Uri.parse(
        '$baseUrl/profile/me',
      ),
      headers: {
        'Authorization':
        'Bearer $token',
        'Content-Type':
        'application/json',
      },
      body: jsonEncode({
        'name': name,
        'email': email,
        'phone': phone,
      }),
    );

    final Map<String, dynamic> body =
    jsonDecode(response.body);

    if (response.statusCode != 200) {
      throw Exception(
        body['message'] ??
            'Failed to update profile',
      );
    }

    final data =
    body['data']
    as Map<String, dynamic>;

    return ProfileModel.fromJson(data);
  }
}