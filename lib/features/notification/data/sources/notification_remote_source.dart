import '../../../../core/network/api_client.dart';
import '../models/notification_model.dart';

class NotificationRemoteSource {
  final ApiClient apiClient;

  const NotificationRemoteSource({
    this.apiClient = const ApiClient(),
  });

  Future<List<NotificationModel>> getNotifications() async {
    final body = await apiClient.get(
      '/notifications/my',
      defaultErrorMessage: 'Failed to load notifications',
    );

    final List<dynamic> data = body['data'] ?? [];

    return data
        .map(
          (item) => NotificationModel.fromJson(
            item as Map<String, dynamic>,
          ),
        )
        .toList();
  }

  Future<void> markAsRead(String notificationId) async {
    await apiClient.patch(
      '/notifications/$notificationId/read',
      defaultErrorMessage: 'Failed to mark notification as read',
    );
  }
}