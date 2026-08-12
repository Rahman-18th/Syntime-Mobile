import '../models/attendance_record_model.dart';
import '../sources/attendance_dummy_source.dart';

class AttendanceRepository {
  final AttendanceDummySource source;

  const AttendanceRepository({
    this.source = const AttendanceDummySource(),
  });

  List<AttendanceRecordModel> getAttendanceRecords() {
    return source.getAttendanceRecords();
  }

  List<AttendanceRecordModel> getAttendanceHistory() {
    return source.getAttendanceHistory();
  }
}