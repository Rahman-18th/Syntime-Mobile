import '../models/schedule_model.dart';
import '../sources/schedule_dummy_source.dart';

class ScheduleRepository {
  final ScheduleDummySource source;

  const ScheduleRepository({
    this.source = const ScheduleDummySource(),
  });

  ScheduleModel getTodaySchedule() {
    return source.getTodaySchedule();
  }
}