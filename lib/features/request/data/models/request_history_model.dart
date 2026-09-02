class RequestHistoryModel {
  final String id;
  final String title;
  final String dateRange;
  final String status;
  final String description;

  final DateTime? startDate;
  final DateTime? endDate;
  final DateTime? submittedAt;

  const RequestHistoryModel({
    required this.id,
    required this.title,
    required this.dateRange,
    required this.status,
    required this.description,
    this.startDate,
    this.endDate,
    this.submittedAt,
  });

  factory RequestHistoryModel.fromJson(
      Map<String, dynamic> json,
      ) {
    final startDate =
    DateTime.tryParse(
      json['startDate']?.toString() ?? '',
    );

    final endDate =
    DateTime.tryParse(
      json['endDate']?.toString() ?? '',
    );

    final submittedAt =
    DateTime.tryParse(
      json['submittedAt']?.toString() ?? '',
    );

    return RequestHistoryModel(
      id: json['id']?.toString() ?? '',

      title: _formatType(
        json['type']?.toString() ?? '',
      ),

      dateRange: _formatDateRange(
        startDate,
        endDate,
      ),

      status: _formatStatus(
        json['status']?.toString() ?? '',
      ),

      description:
      json['reason']?.toString() ?? '-',

      startDate: startDate,
      endDate: endDate,
      submittedAt: submittedAt,
    );
  }

  static String _formatType(
      String type,
      ) {
    switch (type.toLowerCase()) {
      case 'leave':
        return 'Annual Leave';

      case 'permission':
        return 'Permission';

      case 'attendance_correction':
        return 'Attendance Correction';

      default:
        return type;
    }
  }

  static String _formatStatus(
      String status,
      ) {
    if (status.isEmpty) {
      return '-';
    }

    return '${status[0].toUpperCase()}'
        '${status.substring(1).toLowerCase()}';
  }

  static String _formatDateRange(
      DateTime? start,
      DateTime? end,
      ) {
    if (start == null) {
      return '-';
    }

    final startText =
    _formatDate(start);

    if (end == null ||
        _isSameDate(start, end)) {
      return startText;
    }

    return '$startText - ${_formatDate(end)}';
  }

  static String _formatDate(
      DateTime date,
      ) {
    final local = date.toLocal();

    final day =
    local.day.toString().padLeft(2, '0');

    final month =
    local.month.toString().padLeft(2, '0');

    return '$day/$month/${local.year}';
  }

  static bool _isSameDate(
      DateTime a,
      DateTime b,
      ) {
    final first = a.toLocal();
    final second = b.toLocal();

    return first.year == second.year &&
        first.month == second.month &&
        first.day == second.day;
  }
}