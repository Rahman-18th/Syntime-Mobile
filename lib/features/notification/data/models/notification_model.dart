class NotificationModel {
  final String id;
  final String title;
  final String message;
  final String time;
  final String type;
  final bool isUnread;

  final DateTime? createdAt;
  final DateTime? readAt;

  const NotificationModel({
    required this.id,
    required this.title,
    required this.message,
    required this.time,
    required this.type,
    required this.isUnread,
    this.createdAt,
    this.readAt,
  });

  factory NotificationModel.fromJson(
      Map<String, dynamic> json,
      ) {
    final createdAt =
    DateTime.tryParse(
      json['createdAt']?.toString() ?? '',
    );

    final readAt =
    DateTime.tryParse(
      json['readAt']?.toString() ?? '',
    );

    final isRead =
        json['isRead'] == true;

    return NotificationModel(
      id: json['id']?.toString() ?? '',

      title:
      json['title']?.toString() ??
          'Notification',

      message:
      json['message']?.toString() ?? '',

      time:
      _formatRelativeTime(createdAt),

      type:
      _formatType(
        json['type']?.toString() ?? '',
      ),

      isUnread: !isRead,

      createdAt: createdAt,
      readAt: readAt,
    );
  }

  static String _formatType(
      String type,
      ) {
    switch (type.toLowerCase()) {
      case 'request_review':
        return 'Request';

      case 'attendance':
        return 'Attendance';

      case 'payroll':
        return 'Payroll';

      case 'schedule':
        return 'Schedule';

      case 'announcement':
        return 'Announcement';

      default:
        if (type.isEmpty) {
          return 'General';
        }

        return type;
    }
  }

  static String _formatRelativeTime(
      DateTime? value,
      ) {
    if (value == null) {
      return '-';
    }

    final local =
    value.toLocal();

    final now =
    DateTime.now();

    final difference =
    now.difference(local);

    if (difference.isNegative) {
      return _formatDateTime(local);
    }

    if (difference.inMinutes < 1) {
      return 'Just now';
    }

    if (difference.inMinutes < 60) {
      return '${difference.inMinutes} min ago';
    }

    if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    }

    if (difference.inDays == 1) {
      return 'Yesterday';
    }

    if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    }

    return _formatDateTime(local);
  }

  static String _formatDateTime(
      DateTime value,
      ) {
    final day =
    value.day.toString().padLeft(2, '0');

    final month =
    value.month.toString().padLeft(2, '0');

    return '$day/$month/${value.year}';
  }
}