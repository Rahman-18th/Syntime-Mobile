class AttendanceRecordModel {
  final String date;
  final String day;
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
    required this.checkIn,
    required this.checkOut,
    required this.totalHours,
    required this.location,
    required this.status,
    required this.note,
    required this.lateMinutes,
  });
}