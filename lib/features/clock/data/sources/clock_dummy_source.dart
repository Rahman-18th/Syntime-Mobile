import '../models/clock_status_model.dart';

class ClockDummySource {
  const ClockDummySource();

  ClockStatusModel getClockStatus() {
    return const ClockStatusModel(
      employeeName: 'Agus Jemabs',
      attendanceStatus: 'Ready to Clock In',
      shiftName: 'Morning Shift',
      shiftTime: '08:00 - 17:00',
      checkInTime: '--:--',
      checkOutTime: '--',

      totalHours: '--',

      // Office location.
      officeName: 'Optik I See You Glasses',
      officeAddress: 'Jl. Sunan Ampel No.5, Sidamulya, Kedungmalang, Kec. Sumbang, Kabupaten Banyumas, Jawa Tengah 53124',
      officeLatitude: -7.39281419612629,
      officeLongitude: 109.24961059658804,
      allowedRadiusMeters: 150,

      hasCheckedIn: false,
      hasCheckedOut: false,
    );
  }
}