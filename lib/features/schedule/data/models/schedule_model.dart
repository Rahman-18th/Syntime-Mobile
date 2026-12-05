class ScheduleModel {
  final String shiftName;
  final String dateLabel;
  final String startTime;
  final String endTime;
  final String duration;
  final String workLocation;
  final String department;
  final String company;
  final bool hasTodaySchedule;
  final List<ScheduleUpcomingModel> upcomingSchedules;

  const ScheduleModel({
    required this.shiftName,
    required this.dateLabel,
    required this.startTime,
    required this.endTime,
    required this.duration,
    required this.workLocation,
    required this.department,
    required this.company,
    required this.hasTodaySchedule,
    required this.upcomingSchedules,
  });

  factory ScheduleModel.fromJson(Map<String, dynamic> json) {
    final today = json['today'] as Map<String, dynamic>?;
    final rawUpcoming = json['upcoming'] as List<dynamic>? ?? const [];

    return ScheduleModel(
      shiftName: today?['shiftName']?.toString() ?? 'No Shift Today',
      dateLabel: _formatWorkDate(json['workDate']?.toString()),
      startTime: today?['startTime']?.toString() ?? '--:--',
      endTime: today?['endTime']?.toString() ?? '--:--',
      duration: today?['duration']?.toString() ?? '--',
      workLocation: json['workLocation']?.toString() ?? '-',
      department: json['department']?.toString() ?? '-',
      company: json['company']?.toString() ?? '-',
      hasTodaySchedule: today != null,
      upcomingSchedules: rawUpcoming
          .map(
            (item) => ScheduleUpcomingModel.fromJson(
              item as Map<String, dynamic>,
            ),
          )
          .toList(),
    );
  }

  static String _formatWorkDate(String? rawDate) {
    if (rawDate == null || rawDate.isEmpty) {
      return '-';
    }

    final parsed = DateTime.tryParse(rawDate);
    if (parsed == null) {
      return rawDate;
    }

    const days = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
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

    return '${days[parsed.weekday - 1]}, ${parsed.day} ${months[parsed.month - 1]} ${parsed.year}';
  }
}

class ScheduleUpcomingModel {
  final String title;
  final String subtitle;

  const ScheduleUpcomingModel({
    required this.title,
    required this.subtitle,
  });

  factory ScheduleUpcomingModel.fromJson(Map<String, dynamic> json) {
    final status = json['status']?.toString().toLowerCase() ?? 'off';
    final shiftName = json['shiftName']?.toString();
    final startTime = json['startTime']?.toString();
    final endTime = json['endTime']?.toString();

    final String subtitle;
    if (shiftName != null && startTime != null && endTime != null && status == 'scheduled') {
      subtitle = '$shiftName • $startTime - $endTime';
    } else if (status == 'holiday') {
      subtitle = 'Holiday';
    } else if (status == 'leave') {
      subtitle = 'Leave';
    } else if (status == 'permission') {
      subtitle = 'Permission';
    } else {
      subtitle = 'Off Day';
    }

    return ScheduleUpcomingModel(
      title: json['dayTitle']?.toString() ?? json['date']?.toString() ?? '-',
      subtitle: subtitle,
    );
  }
}