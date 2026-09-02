import '../models/attendance_record_model.dart';
import '../sources/attendance_remote_source.dart';

class AttendanceRepository {
  final AttendanceRemoteSource source;

  const AttendanceRepository({
    this.source =
    const AttendanceRemoteSource(),
  });

  Future<List<AttendanceRecordModel>>
  getAttendanceRecords({
    int? month,
    int? year,
  }) {
    return source.getAttendanceRecords(
      month: month,
      year: year,
    );
  }

  Future<List<AttendanceRecordModel>>
  getAttendanceHistory() {
    return source.getAttendanceRecords();
  }
}