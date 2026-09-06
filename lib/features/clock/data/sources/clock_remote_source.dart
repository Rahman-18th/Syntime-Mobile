import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../../core/config/api_config.dart';
import '../../../auth/data/sources/auth_local_source.dart';
import '../models/clock_status_model.dart';

class ClockRemoteSource {
  final AuthLocalSource authLocalSource;

  const ClockRemoteSource({
    this.authLocalSource =
    const AuthLocalSource(),
  });

  Future<String> _getToken() async {
    final token =
    await authLocalSource.getToken();

    if (token == null || token.isEmpty) {
      throw Exception(
        'Authentication token not found',
      );
    }

    return token;
  }

  Future<ClockStatusModel>
  getClockStatus() async {
    final token = await _getToken();

    final response = await http.get(
      Uri.parse(
        '${ApiConfig.baseUrl}/attendances/clock-status',
      ),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type':
        'application/json',
      },
    );

    final Map<String, dynamic> body =
    jsonDecode(response.body);

    if (response.statusCode != 200) {
      throw Exception(
        body['message'] ??
            'Failed to load clock status',
      );
    }

    final data =
    body['data']
    as Map<String, dynamic>;

    return ClockStatusModel.fromJson(
      data,
    );
  }

  Future<void> clockIn({
    required double latitude,
    required double longitude,
  }) async {
    final token = await _getToken();

    final response = await http.post(
      Uri.parse(
        '${ApiConfig.baseUrl}/attendances/clock-in',
      ),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type':
        'application/json',
      },
      body: jsonEncode({
        'latitude': latitude,
        'longitude': longitude,
      }),
    );

    final Map<String, dynamic> body =
    jsonDecode(response.body);

    if (response.statusCode != 201) {
      throw Exception(
        body['message'] ??
            'Clock in failed',
      );
    }
  }

  Future<void> clockOut({
    required double latitude,
    required double longitude,
  }) async {
    final token = await _getToken();

    final response = await http.patch(
      Uri.parse(
        '${ApiConfig.baseUrl}/attendances/clock-out',
      ),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type':
        'application/json',
      },
      body: jsonEncode({
        'latitude': latitude,
        'longitude': longitude,
      }),
    );

    final Map<String, dynamic> body =
    jsonDecode(response.body);

    if (response.statusCode != 200) {
      throw Exception(
        body['message'] ??
            'Clock out failed',
      );
    }
  }
}