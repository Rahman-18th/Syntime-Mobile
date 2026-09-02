import '../models/notification_model.dart';

import '../sources/notification_remote_source.dart';

class NotificationRepository {
  final NotificationRemoteSource source;

  const NotificationRepository({
    this.source =
    const NotificationRemoteSource(),
  });

  Future<List<NotificationModel>>
  getNotifications() {
    return source.getNotifications();
  }

  Future<void> markAsRead(
      String notificationId,
      ) {
    return source.markAsRead(
      notificationId,
    );
  }
}