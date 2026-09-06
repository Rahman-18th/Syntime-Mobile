import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../../core/config/api_config.dart';
import '../../../auth/data/sources/auth_local_source.dart';
import '../models/attendance_record_model.dart';

class AttendanceRemoteSource {
  final AuthLocalSource authLocalSource;

  const AttendanceRemoteSource({
    this.authLocalSource = const AuthLocalSource(),
  });

  Future<List<AttendanceRecordModel>> getAttendanceRecords({
    int? month,
    int? year,
  }) async {
    final token = await authLocalSource.getToken();

    if (token == null || token.isEmpty) {
      throw Exception(
        'Authentication token not found',
      );
    }

    final uri = Uri.parse(
      '${ApiConfig.baseUrl}/attendances/my',
    ).replace(
      queryParameters: month != null && year != null
          ? {
              'month': month.toString(),
              'year': year.toString(),
            }
          : null,
    );

    final response = await http.get(
      uri,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    final Map<String, dynamic> body = jsonDecode(response.body);

    if (response.statusCode != 200) {
      throw Exception(
        body['message'] ?? 'Failed to load attendance records',
      );
    }

    final data = body['data'] as List<dynamic>? ?? [];

    return data
        .map(
          (item) => AttendanceRecordModel.fromJson(
            item as Map<String, dynamic>,
          ),
        )
        .toList();
  }
}
