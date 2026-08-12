import '../models/attendance_log_model.dart';
import '../models/attendance_summary_model.dart';
import '../sources/home_dummy_source.dart';

class HomeRepository {
  final HomeDummySource source;

  const HomeRepository({
    this.source = const HomeDummySource(),
  });

  AttendanceSummaryModel getTodaySummary() {
    return source.getTodaySummary();
  }

  List<AttendanceLogModel> getAttendanceLogs() {
    return source.getAttendanceLogs();
  }

  List<String> getAnnouncements() {
    return source.getAnnouncements();
  }
}