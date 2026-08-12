import '../models/notification_model.dart';

class NotificationDummySource {
  const NotificationDummySource();

  List<NotificationModel> getNotifications() {
    return const [
      NotificationModel(
        title: 'Leave request approved',
        message: 'Your annual leave request has been approved by HR.',
        time: '10 min ago',
        type: 'Request',
        isUnread: true,
      ),
      NotificationModel(
        title: 'Clock out reminder',
        message: 'Do not forget to clock out before leaving work.',
        time: 'Today, 16:45',
        type: 'Attendance',
        isUnread: true,
      ),
      NotificationModel(
        title: 'Payroll available',
        message: 'Your November payslip is now available.',
        time: 'Today, 09:00',
        type: 'Payroll',
        isUnread: true,
      ),
      NotificationModel(
        title: 'Shift schedule updated',
        message: 'Your shift schedule for next week has been updated.',
        time: 'Yesterday',
        type: 'Schedule',
        isUnread: false,
      ),
      NotificationModel(
        title: 'HR announcement',
        message: 'Please submit leave requests at least 3 days before leave date.',
        time: '2 days ago',
        type: 'Announcement',
        isUnread: false,
      ),
    ];
  }
}