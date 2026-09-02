import '../models/attendance_log_model.dart';
import '../models/attendance_summary_model.dart';
import '../sources/home_dummy_source.dart';
import '../sources/home_remote_source.dart';

class HomeRepository {
  final HomeRemoteSource remoteSource;
  final HomeDummySource dummySource;

  const HomeRepository({
    this.remoteSource =
    const HomeRemoteSource(),
    this.dummySource =
    const HomeDummySource(),
  });

  Future<AttendanceSummaryModel>
  getTodaySummary() {
    return remoteSource.getTodaySummary();
  }

  Future<List<AttendanceLogModel>>
  getAttendanceLogs() {
    return remoteSource
        .getAttendanceLogs();
  }

  List<String> getAnnouncements() {
    return dummySource.getAnnouncements();
  }
}