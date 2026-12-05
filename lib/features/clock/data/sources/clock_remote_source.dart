import '../../../../core/network/api_client.dart';
import '../models/clock_status_model.dart';

class ClockRemoteSource {
  final ApiClient apiClient;

  const ClockRemoteSource({
    this.apiClient = const ApiClient(),
  });

  Future<ClockStatusModel> getClockStatus() async {
    final body = await apiClient.get(
      '/attendances/clock-status',
      defaultErrorMessage: 'Failed to load clock status',
    );

    final data = body['data'] as Map<String, dynamic>?;
    if (data == null) {
      throw const ApiException('Invalid clock status response from server.');
    }

    return ClockStatusModel.fromJson(data);
  }

  Future<void> clockIn({
    required double latitude,
    required double longitude,
    required String selfiePath,
    required bool isMocked,
    required String deviceId,
  }) async {
    await apiClient.multipartPost(
      '/attendances/clock-in',
      method: 'POST',
      fileField: 'selfie',
      filePath: selfiePath,
      expectedStatusCodes: const [201],
      defaultErrorMessage: 'Clock in failed. Please try again.',
      fields: {
        'latitude': latitude.toString(),
        'longitude': longitude.toString(),
        'isMocked': isMocked.toString(),
        'deviceId': deviceId,
      },
    );
  }

  Future<void> clockOut({
    required double latitude,
    required double longitude,
    required String selfiePath,
    required bool isMocked,
    required String deviceId,
  }) async {
    await apiClient.multipartPost(
      '/attendances/clock-out',
      method: 'PATCH',
      fileField: 'selfie',
      filePath: selfiePath,
      expectedStatusCodes: const [200],
      defaultErrorMessage: 'Clock out failed. Please try again.',
      fields: {
        'latitude': latitude.toString(),
        'longitude': longitude.toString(),
        'isMocked': isMocked.toString(),
        'deviceId': deviceId,
      },
    );
  }
}