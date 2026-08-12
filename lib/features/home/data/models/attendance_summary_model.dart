class AttendanceSummaryModel {
  final String greeting;
  final String employeeName;
  final String employeeRole;
  final String workLocation;
  final String todayLabel;
  final String? avatarAsset;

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
}