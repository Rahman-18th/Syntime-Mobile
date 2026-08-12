import '../models/notification_model.dart';
import '../sources/notification_dummy_source.dart';

class NotificationRepository {
  final NotificationDummySource source;

  const NotificationRepository({
    this.source = const NotificationDummySource(),
  });

  List<NotificationModel> getNotifications() {
    return source.getNotifications();
  }
}