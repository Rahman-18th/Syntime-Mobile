import '../models/schedule_model.dart';

class ScheduleDummySource {
  const ScheduleDummySource();

  ScheduleModel getTodaySchedule() {
    return const ScheduleModel(
      shiftName: 'Morning Shift',
      dateLabel: 'Thursday, 23 November 2026',
      startTime: '08:00',
      endTime: '17:00',
      duration: '9h',
      workLocation: 'Head Office, Jakarta',
      department: 'Product Design',
      supervisor: 'Rina Marlina',
      upcomingSchedules: [
        ScheduleUpcomingModel(
          title: 'Tomorrow',
          subtitle: 'Morning Shift • 08:00 - 17:00',
        ),
        ScheduleUpcomingModel(
          title: 'Weekend',
          subtitle: 'Off Day',
        ),
      ],
    );
  }
}