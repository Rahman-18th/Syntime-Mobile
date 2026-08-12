import '../models/attendance_log_model.dart';
import '../models/attendance_summary_model.dart';

class HomeDummySource {
  const HomeDummySource();

  AttendanceSummaryModel getTodaySummary() {
    return const AttendanceSummaryModel(
      greeting: 'Good Morning,',
      employeeName: 'Agus Jemabs',
      employeeRole: 'Kepala MBG',
      workLocation: 'Head Office, Jakarta',
      todayLabel: 'Thursday, 23 November 2026',
      avatarAsset: 'icons/owner.png',
      attendanceStatus: 'Present',
      checkInTime: '07:58',
      checkOutTime: '--:--',
      totalHours: '04h 12m',
      shiftName: 'Morning Shift',
      shiftTime: '08:00 - 17:00',
      shiftLocation: 'Head Office',
      remainingLeave: 12,
      presentCount: 15,
      lateCount: 2,
      leaveCount: 1,
      absentCount: 0,
      notificationCount: 3,
    );
  }

  List<AttendanceLogModel> getAttendanceLogs() {
    return const [
      AttendanceLogModel(
        date: '23',
        day: 'Thu',
        checkIn: '07:58',
        checkOut: '--:--',
        totalHours: '04h 12m',
        location: 'Head Office, Jakarta',
        status: 'Present',
      ),
      AttendanceLogModel(
        date: '22',
        day: 'Wed',
        checkIn: '08:12',
        checkOut: '17:05',
        totalHours: '07h 53m',
        location: 'Head Office, Jakarta',
        status: 'Late',
      ),
      AttendanceLogModel(
        date: '21',
        day: 'Tue',
        checkIn: '--:--',
        checkOut: '--:--',
        totalHours: '--',
        location: 'Annual Leave',
        status: 'Leave',
      ),
    ];
  }

  List<String> getAnnouncements() {
    return const [
      'Payroll for November is available. Please check your payslip.',
      'Shift schedule for next week has been updated by HR.',
      'Please submit leave requests at least 3 days before your leave date.',
    ];
  }
}