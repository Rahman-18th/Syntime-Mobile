import '../models/attendance_record_model.dart';

class AttendanceDummySource {
  const AttendanceDummySource();

  List<AttendanceRecordModel> getAttendanceRecords() {
    return const [
      AttendanceRecordModel(
        date: '23',
        day: 'Thu',
        checkIn: '07:58',
        checkOut: '17:00',
        totalHours: '08h 02m',
        location: 'Head Office, Jakarta',
        status: 'Present',
        note: 'On time attendance.',
        lateMinutes: 0,
      ),
      AttendanceRecordModel(
        date: '22',
        day: 'Wed',
        checkIn: '08:12',
        checkOut: '17:05',
        totalHours: '07h 53m',
        location: 'Head Office, Jakarta',
        status: 'Late',
        note: 'Late by 12 minutes.',
        lateMinutes: 12,
      ),
      AttendanceRecordModel(
        date: '21',
        day: 'Tue',
        checkIn: '--:--',
        checkOut: '--:--',
        totalHours: '--',
        location: 'Annual Leave',
        status: 'Leave',
        note: 'Approved annual leave.',
        lateMinutes: 0,
      ),
      AttendanceRecordModel(
        date: '20',
        day: 'Mon',
        checkIn: '07:59',
        checkOut: '17:00',
        totalHours: '08h 01m',
        location: 'Head Office, Jakarta',
        status: 'Present',
        note: 'On time attendance.',
        lateMinutes: 0,
      ),
      AttendanceRecordModel(
        date: '19',
        day: 'Sun',
        checkIn: '--:--',
        checkOut: '--:--',
        totalHours: '--',
        location: 'Weekend',
        status: 'Off Day',
        note: 'Scheduled day off.',
        lateMinutes: 0,
      ),
      AttendanceRecordModel(
        date: '18',
        day: 'Sat',
        checkIn: '--:--',
        checkOut: '--:--',
        totalHours: '--',
        location: 'No attendance record',
        status: 'Absent',
        note: 'No clock in record found.',
        lateMinutes: 0,
      ),
    ];
  }

  List<AttendanceRecordModel> getAttendanceHistory() {
    return getAttendanceRecords();
  }
}