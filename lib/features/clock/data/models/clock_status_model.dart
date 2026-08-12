class ClockStatusModel {
  final String employeeName;
  final String attendanceStatus;

  final String shiftName;
  final String shiftTime;

  final String checkInTime;
  final String checkOutTime;
  final String totalHours;

  final String officeName;
  final String officeAddress;
  final double officeLatitude;
  final double officeLongitude;
  final double allowedRadiusMeters;

  final bool hasCheckedIn;
  final bool hasCheckedOut;

  const ClockStatusModel({
    required this.employeeName,
    required this.attendanceStatus,
    required this.shiftName,
    required this.shiftTime,
    required this.checkInTime,
    required this.checkOutTime,
    required this.totalHours,
    required this.officeName,
    required this.officeAddress,
    required this.officeLatitude,
    required this.officeLongitude,
    required this.allowedRadiusMeters,
    required this.hasCheckedIn,
    required this.hasCheckedOut,
  });
}