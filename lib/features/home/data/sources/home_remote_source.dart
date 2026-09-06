import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../../core/config/api_config.dart';
import '../../../auth/data/sources/auth_local_source.dart';
import '../models/attendance_summary_model.dart';
import '../models/attendance_log_model.dart';
import '../models/announcement_model.dart';

class HomeRemoteSource {
  final AuthLocalSource authLocalSource;

  const HomeRemoteSource({
    this.authLocalSource =
    const AuthLocalSource(),
  });

  Future<AttendanceSummaryModel>
  getTodaySummary() async {
    final token =
    await authLocalSource.getToken();

    if (token == null || token.isEmpty) {
      throw Exception(
        'Authentication token not found',
      );
    }

    final response = await http.get(
      Uri.parse(
        '${ApiConfig.baseUrl}/dashboard/me',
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
            'Failed to load dashboard',
      );
    }

    final data =
    body['data']
    as Map<String, dynamic>;

    return AttendanceSummaryModel
        .fromJson(data);
  }

  Future<List<AttendanceLogModel>>
  getAttendanceLogs() async {
    final token =
    await authLocalSource.getToken();

    if (token == null || token.isEmpty) {
      throw Exception(
        'Authentication token not found',
      );
    }

    final response = await http.get(
      Uri.parse(
        '${ApiConfig.baseUrl}/attendances/my',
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
            'Failed to load attendance history',
      );
    }

    final data =
        body['data'] as List<dynamic>? ??
            [];

    return data
        .map(
          (item) =>
          AttendanceLogModel.fromJson(
            item as Map<String, dynamic>,
          ),
    )
        .toList();
  }

  Future<List<AnnouncementModel>>
  getAnnouncements() async {
    final token =
    await authLocalSource.getToken();

    if (token == null || token.isEmpty) {
      throw Exception(
        'Authentication token not found',
      );
    }

    final response = await http.get(
      Uri.parse(
        '${ApiConfig.baseUrl}/announcements/published',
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
            'Failed to load announcements',
      );
    }

    final data =
        body['data'] as List<dynamic>? ??
            [];

    return data
        .map(
          (item) =>
          AnnouncementModel.fromJson(
            item as Map<String, dynamic>,
          ),
    )
        .toList();
  }
}