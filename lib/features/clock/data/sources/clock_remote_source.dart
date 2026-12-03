import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../../../core/config/api_config.dart';
import '../../../auth/data/sources/auth_local_source.dart';
import '../models/clock_status_model.dart';

class ClockRemoteSource {
  static const Duration _requestTimeout = Duration(seconds: 15);
  static const Duration _uploadTimeout = Duration(seconds: 30);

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

    final response = await _runWithNetworkHandling(
      () => http
          .get(
            Uri.parse(
              '${ApiConfig.baseUrl}/attendances/clock-status',
            ),
            headers: {
              'Authorization': 'Bearer $token',
              'Content-Type': 'application/json',
            },
          )
          .timeout(_requestTimeout),
    );

    final body = _safeDecodeJson(
      response.body,
      response.statusCode,
    );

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
    required String selfiePath,
    required bool isMocked,
    required String deviceId,
  }) async {
    await _submitAttendanceMultipart(
      method: 'POST',
      path: '/attendances/clock-in',
      expectedStatusCode: 201,
      defaultErrorMessage: 'Clock in failed. Please try again.',
      latitude: latitude,
      longitude: longitude,
      selfiePath: selfiePath,
      isMocked: isMocked,
      deviceId: deviceId,
    );
  }

  Future<void> clockOut({
    required double latitude,
    required double longitude,
    required String selfiePath,
    required bool isMocked,
    required String deviceId,
  }) async {
    await _submitAttendanceMultipart(
      method: 'PATCH',
      path: '/attendances/clock-out',
      expectedStatusCode: 200,
      defaultErrorMessage: 'Clock out failed. Please try again.',
      latitude: latitude,
      longitude: longitude,
      selfiePath: selfiePath,
      isMocked: isMocked,
      deviceId: deviceId,
    );
  }

  Future<void> _submitAttendanceMultipart({
    required String method,
    required String path,
    required int expectedStatusCode,
    required String defaultErrorMessage,
    required double latitude,
    required double longitude,
    required String selfiePath,
    required bool isMocked,
    required String deviceId,
  }) async {
    final token = await _getToken();

    final file = File(selfiePath);
    if (!await file.exists()) {
      throw Exception(
        'Selfie photo was not found. Please retake your selfie.',
      );
    }

    final request = http.MultipartRequest(
      method,
      Uri.parse('${ApiConfig.baseUrl}$path'),
    )
      ..headers['Authorization'] = 'Bearer $token'
      ..fields['latitude'] = latitude.toString()
      ..fields['longitude'] = longitude.toString()
      ..fields['isMocked'] = isMocked.toString()
      ..fields['deviceId'] = deviceId;

    request.files.add(
      await http.MultipartFile.fromPath('selfie', selfiePath),
    );

    final response = await _runWithNetworkHandling(() async {
      final streamed = await request.send().timeout(_uploadTimeout);
      return http.Response.fromStream(streamed).timeout(_uploadTimeout);
    });

    if (response.statusCode == expectedStatusCode) {
      return;
    }

    if (response.statusCode == 401) {
      throw Exception(
        'Your session has expired. Please sign in again.',
      );
    }

    final body = _tryDecodeJson(response.body);
    final serverMessage = body?['message']?.toString().trim();

    if (serverMessage != null && serverMessage.isNotEmpty) {
      throw Exception(serverMessage);
    }

    throw Exception(
      '$defaultErrorMessage (HTTP ${response.statusCode})',
    );
  }

  Future<http.Response> _runWithNetworkHandling(
    Future<http.Response> Function() requestFn,
  ) async {
    try {
      return await requestFn();
    } on TimeoutException {
      throw Exception(
        'Connection timed out. Please check your internet connection and try again.',
      );
    } on SocketException {
      throw Exception(
        'No internet connection. Please check your network and try again.',
      );
    } on http.ClientException {
      throw Exception(
        'Unable to reach the server. Please try again later.',
      );
    }
  }

  Map<String, dynamic> _safeDecodeJson(
    String rawBody,
    int statusCode,
  ) {
    final decoded = _tryDecodeJson(rawBody);
    if (decoded == null) {
      throw Exception(
        'Server returned an unexpected response (HTTP $statusCode). Please try again.',
      );
    }
    return decoded;
  }

  Map<String, dynamic>? _tryDecodeJson(String rawBody) {
    final trimmed = rawBody.trim();
    if (trimmed.isEmpty) {
      return null;
    }

    try {
      final decoded = jsonDecode(trimmed);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
      return null;
    } on FormatException {
      return null;
    }
  }
}