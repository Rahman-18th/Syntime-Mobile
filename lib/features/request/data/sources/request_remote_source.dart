import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../../../core/config/api_config.dart';
import '../../../auth/data/sources/auth_local_source.dart';

import '../models/request_history_model.dart';
import '../models/request_summary_model.dart';
import 'package:flutter/foundation.dart';

class RequestRemoteSource {
  final AuthLocalSource authLocalSource;

  const RequestRemoteSource({
    this.authLocalSource =
    const AuthLocalSource(),
  });

  Future<String> _getToken() async {
    final token =
    await authLocalSource.getToken();

    if (token == null ||
        token.isEmpty) {
      throw Exception(
        'Authentication token not found',
      );
    }

    return token;
  }

  Future<List<RequestHistoryModel>>
  getRequestHistory() async {
    final token = await _getToken();

    final response = await http.get(
      Uri.parse(
        '${ApiConfig.baseUrl}/requests/my',
      ),
      headers: {
        'Authorization':
        'Bearer $token',
        'Content-Type':
        'application/json',
      },
    );

    final body =
    jsonDecode(response.body);

    if (response.statusCode != 200) {
      throw Exception(
        body['message'] ??
            'Failed to load requests',
      );
    }

    final List<dynamic> data =
        body['data'] ?? [];

    return data
        .map(
          (item) =>
          RequestHistoryModel.fromJson(
            item as Map<String, dynamic>,
          ),
    )
        .toList();
  }

  Future<RequestSummaryModel>
  getRequestSummary() async {
    final token = await _getToken();

    final responses =
    await Future.wait([
      http.get(
        Uri.parse(
          '${ApiConfig.baseUrl}/profile/me',
        ),
        headers: {
          'Authorization':
          'Bearer $token',
          'Content-Type':
          'application/json',
        },
      ),
      http.get(
        Uri.parse(
          '${ApiConfig.baseUrl}/requests/my',
        ),
        headers: {
          'Authorization':
          'Bearer $token',
          'Content-Type':
          'application/json',
        },
      ),
    ]);

    final profileResponse =
    responses[0];

    final requestResponse =
    responses[1];

    final profileBody =
    jsonDecode(
      profileResponse.body,
    );

    final requestBody =
    jsonDecode(
      requestResponse.body,
    );

    if (profileResponse.statusCode !=
        200) {
      throw Exception(
        profileBody['message'] ??
            'Failed to load employee profile',
      );
    }

    if (requestResponse.statusCode !=
        200) {
      throw Exception(
        requestBody['message'] ??
            'Failed to load requests',
      );
    }

    final Map<String, dynamic>
    profile =
    profileBody['data'];

    final List<dynamic> requests =
        requestBody['data'] ?? [];

    final pendingRequests =
        requests.where((item) {
          return item['status']
              ?.toString()
              .toLowerCase() ==
              'pending';
        }).length;

    final now = DateTime.now();

    final approvedThisMonth =
        requests.where((item) {
          if (item['status']
              ?.toString()
              .toLowerCase() !=
              'approved') {
            return false;
          }

          final submittedAt =
          DateTime.tryParse(
            item['submittedAt']
                ?.toString() ??
                '',
          );

          if (submittedAt == null) {
            return false;
          }

          final local =
          submittedAt.toLocal();

          return local.year ==
              now.year &&
              local.month ==
                  now.month;
        }).length;

    return RequestSummaryModel(
      employeeName:
      profile['name']
          ?.toString() ??
          '-',

      employeeId:
      profile['employeeId']
          ?.toString() ??
          '-',

      jobPosition:
      profile['position']
          ?.toString() ??
          '-',

      status:
      _formatWorkType(
        profile['workType']
            ?.toString() ??
            '',
      ),

      pendingRequests:
      pendingRequests,

      approvedThisMonth:
      approvedThisMonth,

      availableLeave: null,
    );
  }

  Future<RequestHistoryModel>
  submitRequest({
    required String type,
    required DateTime startDate,
    required DateTime endDate,
    required String reason,
  }) async {
    final token = await _getToken();

    final response = await http.post(
      Uri.parse(
        '${ApiConfig.baseUrl}/requests',
      ),
      headers: {
        'Authorization':
        'Bearer $token',
        'Content-Type':
        'application/json',
      },
      body: jsonEncode({
        'type': type,

        'startDate':
        _dateOnly(startDate),

        'endDate':
        _dateOnly(endDate),

        'reason': reason,
      }),
    );

    final body =
    jsonDecode(response.body);

    if (response.statusCode != 201) {
      throw Exception(
        body['message'] ??
            'Failed to submit request',
      );
    }

    return RequestHistoryModel.fromJson(
      body['data']
      as Map<String, dynamic>,
    );
  }

  Future<void> uploadAttachment({
    required String requestId,
    required String filePath,
  }) async {
    final token = await _getToken();

    final file = File(filePath);

    if (!await file.exists()) {
      throw Exception(
        'Selected attachment file was not found',
      );
    }

    final request =
    http.MultipartRequest(
      'POST',
      Uri.parse(
        '${ApiConfig.baseUrl}/requests/$requestId/attachments',
      ),
    );

    request.headers.addAll({
      'Authorization':
      'Bearer $token',
    });

    request.files.add(
      await http.MultipartFile.fromPath(
        'file',
        filePath,
      ),
    );

    final streamedResponse =
    await request.send();

    final response =
    await http.Response.fromStream(
      streamedResponse,
    );

    if (response.statusCode != 201) {
      String message =
          'Failed to upload attachment';

      try {
        final body =
            jsonDecode(response.body);

        if (body is Map<String, dynamic>) {
          message =
              body['message']?.toString() ??
                  message;
        }
      } catch (_) {
        message =
        'Attachment upload failed '
            '(HTTP ${response.statusCode})';

        debugPrint(
          'UPLOAD RESPONSE: ${response.body}',
        );
      }

      throw Exception(message);
    }
  }

  String _dateOnly(
      DateTime date,
      ) {
    final year =
    date.year.toString();

    final month =
    date.month
        .toString()
        .padLeft(2, '0');

    final day =
    date.day
        .toString()
        .padLeft(2, '0');

    return '$year-$month-$day';
  }

  String _formatWorkType(
      String value,
      ) {
    switch (value.toLowerCase()) {
      case 'full_time':
        return 'Full Time';

      case 'part_time':
        return 'Part Time';

      case 'contract':
        return 'Contract';

      case 'intern':
        return 'Intern';

      default:
        return value.isEmpty
            ? '-'
            : value;
    }
  }
}