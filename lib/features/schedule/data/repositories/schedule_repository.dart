import '../models/schedule_model.dart';
import '../sources/schedule_remote_source.dart';

class ScheduleRepository {
  final ScheduleRemoteSource source;

  const ScheduleRepository({
    this.source = const ScheduleRemoteSource(),
  });

  Future<ScheduleModel> getMySchedule() {
    return source.getMySchedule();
  }
}