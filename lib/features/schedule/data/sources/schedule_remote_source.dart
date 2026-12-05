import '../../../../core/network/api_client.dart';
import '../models/schedule_model.dart';

class ScheduleRemoteSource {
  final ApiClient apiClient;

  const ScheduleRemoteSource({
    this.apiClient = const ApiClient(),
  });

  Future<ScheduleModel> getMySchedule() async {
    final body = await apiClient.get(
      '/schedules/my',
      defaultErrorMessage: 'Failed to load schedule',
    );

    final data = body['data'] as Map<String, dynamic>?;
    if (data == null) {
      throw const ApiException('Invalid schedule response from server.');
    }

    return ScheduleModel.fromJson(data);
  }
}
