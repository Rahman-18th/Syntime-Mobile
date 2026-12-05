import '../../../../core/network/api_client.dart';
import '../models/announcement_model.dart';
import '../models/attendance_log_model.dart';
import '../models/attendance_summary_model.dart';

class HomeRemoteSource {
  final ApiClient apiClient;

  const HomeRemoteSource({
    this.apiClient = const ApiClient(),
  });

  Future<AttendanceSummaryModel> getTodaySummary() async {
    final body = await apiClient.get(
      '/dashboard/me',
      defaultErrorMessage: 'Failed to load dashboard',
    );

    final data = body['data'] as Map<String, dynamic>?;
    if (data == null) {
      throw const ApiException('Invalid dashboard response from server.');
    }

    return AttendanceSummaryModel.fromJson(data);
  }

  Future<List<AttendanceLogModel>> getAttendanceLogs() async {
    final body = await apiClient.get(
      '/attendances/my',
      defaultErrorMessage: 'Failed to load attendance history',
    );

    final data = body['data'] as List<dynamic>? ?? [];

    return data
        .map(
          (item) => AttendanceLogModel.fromJson(
            item as Map<String, dynamic>,
          ),
        )
        .toList();
  }

  Future<List<AnnouncementModel>> getAnnouncements() async {
    final body = await apiClient.get(
      '/announcements/published',
      defaultErrorMessage: 'Failed to load announcements',
    );

    final data = body['data'] as List<dynamic>? ?? [];

    return data
        .map(
          (item) => AnnouncementModel.fromJson(
            item as Map<String, dynamic>,
          ),
        )
        .toList();
  }
}