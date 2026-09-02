import '../models/announcement_model.dart';
import '../models/attendance_log_model.dart';
import '../models/attendance_summary_model.dart';
import '../sources/home_remote_source.dart';

class HomeRepository {
  final HomeRemoteSource remoteSource;

  const HomeRepository({
    this.remoteSource =
    const HomeRemoteSource(),
  });

  Future<AttendanceSummaryModel>
  getTodaySummary() {
    return remoteSource
        .getTodaySummary();
  }

  Future<List<AttendanceLogModel>>
  getAttendanceLogs() {
    return remoteSource
        .getAttendanceLogs();
  }

  Future<List<AnnouncementModel>>
  getAnnouncements() {
    return remoteSource
        .getAnnouncements();
  }
}