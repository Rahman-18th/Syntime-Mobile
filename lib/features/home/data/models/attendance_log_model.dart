class AttendanceLogModel {
  final String date;
  final String day;
  final String checkIn;
  final String checkOut;
  final String totalHours;
  final String location;
  final String status;

  const AttendanceLogModel({
    required this.date,
    required this.day,
    required this.checkIn,
    required this.checkOut,
    required this.totalHours,
    required this.location,
    required this.status,
  });
}