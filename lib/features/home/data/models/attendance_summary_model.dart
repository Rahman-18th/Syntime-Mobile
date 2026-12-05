class AttendanceSummaryModel {
  final String greeting;
  final String employeeName;
  final String employeeRole;
  final String workLocation;
  final String todayLabel;
  final String? avatarAsset;
  final String? avatarUrl;

  final String attendanceStatus;
  final String checkInTime;
  final String checkOutTime;
  final String totalHours;

  final String shiftName;
  final String shiftTime;
  final String shiftLocation;

  final int remainingLeave;
  final int presentCount;
  final int lateCount;
  final int leaveCount;
  final int absentCount;
  final int notificationCount;

  const AttendanceSummaryModel({
    required this.greeting,
    required this.employeeName,
    required this.employeeRole,
    required this.workLocation,
    required this.todayLabel,
    this.avatarAsset,
    this.avatarUrl,
    required this.attendanceStatus,
    required this.checkInTime,
    required this.checkOutTime,
    required this.totalHours,
    required this.shiftName,
    required this.shiftTime,
    required this.shiftLocation,
    required this.remainingLeave,
    required this.presentCount,
    required this.lateCount,
    required this.leaveCount,
    required this.absentCount,
    required this.notificationCount,
  });

  factory AttendanceSummaryModel.fromJson(
      Map<String, dynamic> json,
      ) {
    final employee =
        json['employee'] as Map<String, dynamic>? ?? {};

    final today =
        json['today'] as Map<String, dynamic>? ?? {};

    final schedule =
    json['schedule'] as Map<String, dynamic>?;

    final summary =
        json['summary'] as Map<String, dynamic>? ?? {};

    final totalMinutes =
        today['totalMinutes'] as int? ?? 0;

    return AttendanceSummaryModel(
      greeting: _getGreeting(),

      employeeName:
      employee['name']?.toString() ?? '',

      employeeRole:
      employee['role']?.toString() ?? '',

      workLocation:
      employee['workLocation']?.toString() ?? '',

      todayLabel:
      _formatDate(
        today['date']?.toString(),
      ),

      avatarAsset: null,

      avatarUrl: () {
        final raw = employee['avatarUrl']?.toString().trim();
        return (raw != null && raw.isNotEmpty) ? raw : null;
      }(),

      attendanceStatus:
      _formatStatus(
        today['attendanceStatus']?.toString(),
      ),

      checkInTime:
      today['checkInTime']?.toString() ??
          '--:--',

      checkOutTime:
      today['checkOutTime']?.toString() ??
          '--:--',

      totalHours:
      _formatDuration(totalMinutes),

      shiftName:
      schedule?['shiftName']?.toString() ??
          'No Shift',

      shiftTime:
      schedule == null
          ? '--:-- - --:--'
          : '${schedule['startTime'] ?? '--:--'} - ${schedule['endTime'] ?? '--:--'}',

      shiftLocation:
      schedule?['location']?.toString() ??
          '-',

      remainingLeave:
      json['remainingLeave'] as int? ?? 0,

      presentCount:
      summary['present'] as int? ?? 0,

      lateCount:
      summary['late'] as int? ?? 0,

      leaveCount:
      summary['leave'] as int? ?? 0,

      absentCount:
      summary['absent'] as int? ?? 0,

      notificationCount:
      json['notificationCount'] as int? ?? 0,
    );
  }

  static String _getGreeting() {
    final hour = DateTime.now().hour;

    if (hour < 12) {
      return 'Good Morning,';
    }

    if (hour < 17) {
      return 'Good Afternoon,';
    }

    return 'Good Evening,';
  }

  static String _formatStatus(
      String? value,
      ) {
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

      case 'not_checked_in':
        return 'Not Checked In';

      default:
        return value ?? 'Not Checked In';
    }
  }

  static String _formatDuration(
      int totalMinutes,
      ) {
    if (totalMinutes <= 0) {
      return '--';
    }

    final hours =
        totalMinutes ~/ 60;

    final minutes =
        totalMinutes % 60;

    return '${hours}h ${minutes.toString().padLeft(2, '0')}m';
  }

  static String _formatDate(
      String? value,
      ) {
    if (value == null || value.isEmpty) {
      return '';
    }

    final date =
    DateTime.tryParse(value);

    if (date == null) {
      return value;
    }

    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    const days = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];

    return '${days[date.weekday - 1]}, '
        '${date.day} '
        '${months[date.month - 1]} '
        '${date.year}';
  }
}