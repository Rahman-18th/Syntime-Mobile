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
  final double? officeLatitude;
  final double? officeLongitude;
  final double allowedRadiusMeters;

  final bool hasCheckedIn;
  final bool hasCheckedOut;

  final String? attendanceRecordStatus;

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
    this.attendanceRecordStatus,
  });

  bool get hasOfficeLocation =>
      officeLatitude != null && officeLongitude != null;

  factory ClockStatusModel.fromJson(
      Map<String, dynamic> json,
      ) {
    final office =
        json['office'] as Map<String, dynamic>? ?? {};

    return ClockStatusModel(
      employeeName:
      json['employeeName']?.toString() ?? '',

      attendanceStatus:
      json['attendanceStatus']?.toString() ??
          'Ready to Clock In',

      shiftName:
      json['shiftName']?.toString() ?? 'No Shift',

      shiftTime:
      json['shiftTime']?.toString() ??
          '--:-- - --:--',

      checkInTime:
      json['checkInTime']?.toString() ??
          '--:--',

      checkOutTime:
      json['checkOutTime']?.toString() ??
          '--:--',

      totalHours:
      json['totalHours']?.toString() ??
          '--',

      officeName:
      office['name']?.toString() ?? '-',

      officeAddress:
      office['address']?.toString() ?? '-',

      officeLatitude: _parseNullableDouble(office['latitude']),

      officeLongitude: _parseNullableDouble(office['longitude']),

      allowedRadiusMeters:
      _parseNullableDouble(office['allowedRadiusMeters']) ?? 0,

      hasCheckedIn:
      json['hasCheckedIn'] == true,

      hasCheckedOut:
      json['hasCheckedOut'] == true,

      attendanceRecordStatus:
      json['attendanceRecordStatus']
          ?.toString(),
    );
  }

  static double? _parseNullableDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString().trim());
  }
}