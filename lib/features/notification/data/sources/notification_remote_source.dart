import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../../core/config/api_config.dart';
import '../../../auth/data/sources/auth_local_source.dart';

import '../models/notification_model.dart';

class NotificationRemoteSource {
  final AuthLocalSource authLocalSource;

  const NotificationRemoteSource({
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

  Future<List<NotificationModel>>
  getNotifications() async {
    final token =
    await _getToken();

    final response =
    await http.get(
      Uri.parse(
        '${ApiConfig.baseUrl}/notifications/my',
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
            'Failed to load notifications',
      );
    }

    final List<dynamic> data =
        body['data'] ?? [];

    return data
        .map(
          (item) =>
          NotificationModel.fromJson(
            item as Map<String, dynamic>,
          ),
    )
        .toList();
  }

  Future<void> markAsRead(
      String notificationId,
      ) async {
    final token =
    await _getToken();

    final response =
    await http.patch(
      Uri.parse(
        '${ApiConfig.baseUrl}/notifications/'
            '$notificationId/read',
      ),
      headers: {
        'Authorization':
        'Bearer $token',
        'Content-Type':
        'application/json',
      },
    );

    final body =
    response.body.isNotEmpty
        ? jsonDecode(response.body)
        : null;

    if (response.statusCode != 200) {
      throw Exception(
        body?['message'] ??
            'Failed to mark notification as read',
      );
    }
  }
}