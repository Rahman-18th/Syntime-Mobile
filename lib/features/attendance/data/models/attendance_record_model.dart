class AttendanceRecordModel {
  final String date;
  final String day;
  final DateTime? rawDate;

  final String checkIn;
  final String checkOut;
  final String totalHours;
  final String location;
  final String status;
  final String note;
  final int lateMinutes;

  const AttendanceRecordModel({
    required this.date,
    required this.day,
    required this.rawDate,
    required this.checkIn,
    required this.checkOut,
    required this.totalHours,
    required this.location,
    required this.status,
    required this.note,
    required this.lateMinutes,
  });

  factory AttendanceRecordModel.fromJson(
      Map<String, dynamic> json,
      ) {
    final dateValue = DateTime.tryParse(
      json['date']?.toString() ?? '',
    );

    final checkInValue = DateTime.tryParse(
      json['checkInAt']?.toString() ?? '',
    );

    final checkOutValue = DateTime.tryParse(
      json['checkOutAt']?.toString() ?? '',
    );

    final status = _formatStatus(
      json['status']?.toString(),
    );

    return AttendanceRecordModel(
      date: dateValue == null
          ? '-'
          : dateValue.day
          .toString()
          .padLeft(2, '0'),

      day: dateValue == null
          ? '-'
          : _formatDay(dateValue),

      rawDate: dateValue,

      checkIn: _formatTime(checkInValue),
      checkOut: _formatTime(checkOutValue),

      totalHours: _formatDuration(
        checkInValue,
        checkOutValue,
      ),

      location:
      json['location']?.toString() ?? '-',

      status: status,

      note: _buildNote(status),

      lateMinutes: 0,
    );
  }

  static String _formatDay(DateTime date) {
    const days = [
      'Mon',
      'Tue',
      'Wed',
      'Thu',
      'Fri',
      'Sat',
      'Sun',
    ];

    return days[date.weekday - 1];
  }

  static String _formatTime(DateTime? date) {
    if (date == null) {
      return '--:--';
    }

    final local = date.toLocal();

    return '${local.hour.toString().padLeft(2, '0')}:'
        '${local.minute.toString().padLeft(2, '0')}';
  }

  static String _formatDuration(
      DateTime? checkIn,
      DateTime? checkOut,
      ) {
    if (checkIn == null || checkOut == null) {
      return '--';
    }

    final difference =
    checkOut.difference(checkIn);

    final totalMinutes =
        difference.inMinutes;

    final hours =
        totalMinutes ~/ 60;

    final minutes =
        totalMinutes % 60;

    return '${hours}h '
        '${minutes.toString().padLeft(2, '0')}m';
  }

  static String _formatStatus(String? value) {
    switch (value) {
      case 'present':
        return 'Present';
      case 'late':
        return 'Late';
      case 'leave':
        return 'Leave';
      case 'permission':
        return 'Permission';
      case 'absent':
        return 'Absent';
      default:
        return value ?? '-';
    }
  }

  static String _buildNote(String status) {
    switch (status) {
      case 'Present':
        return 'Attendance recorded successfully.';
      case 'Late':
        return 'Late attendance recorded.';
      case 'Leave':
        return 'Approved leave.';
      case 'Permission':
        return 'Approved permission.';
      case 'Absent':
        return 'No attendance record found.';
      default:
        return '';
    }
  }
}