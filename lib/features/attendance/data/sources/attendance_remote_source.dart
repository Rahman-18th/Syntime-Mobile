import '../../../../core/network/api_client.dart';
import '../models/attendance_record_model.dart';

class AttendanceRemoteSource {
  final ApiClient apiClient;

  const AttendanceRemoteSource({
    this.apiClient = const ApiClient(),
  });

  Future<List<AttendanceRecordModel>> getAttendanceRecords({
    int? month,
    int? year,
  }) async {
    final body = await apiClient.get(
      '/attendances/my',
      queryParameters: month != null && year != null
          ? {
              'month': month.toString(),
              'year': year.toString(),
            }
          : null,
      defaultErrorMessage: 'Failed to load attendance records',
    );

    final data = body['data'] as List<dynamic>? ?? [];

    return data
        .map(
          (item) => AttendanceRecordModel.fromJson(
            item as Map<String, dynamic>,
          ),
        )
        .toList();
  }
}
