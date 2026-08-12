class ScheduleModel {
  final String shiftName;
  final String dateLabel;
  final String startTime;
  final String endTime;
  final String duration;
  final String workLocation;
  final String department;
  final String supervisor;
  final List<ScheduleUpcomingModel> upcomingSchedules;

  const ScheduleModel({
    required this.shiftName,
    required this.dateLabel,
    required this.startTime,
    required this.endTime,
    required this.duration,
    required this.workLocation,
    required this.department,
    required this.supervisor,
    required this.upcomingSchedules,
  });
}

class ScheduleUpcomingModel {
  final String title;
  final String subtitle;

  const ScheduleUpcomingModel({
    required this.title,
    required this.subtitle,
  });
}