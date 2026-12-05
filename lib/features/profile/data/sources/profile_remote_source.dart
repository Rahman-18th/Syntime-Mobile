import '../../../../core/network/api_client.dart';
import '../models/profile_model.dart';

class ProfileRemoteSource {
  final ApiClient apiClient;

  const ProfileRemoteSource({
    this.apiClient = const ApiClient(),
  });

  Future<ProfileModel> getProfile() async {
    final body = await apiClient.get(
      '/profile/me',
      defaultErrorMessage: 'Failed to load profile',
    );

    final data = body['data'] as Map<String, dynamic>?;
    if (data == null) {
      throw const ApiException('Invalid profile response from server.');
    }

    return ProfileModel.fromJson(data);
  }

  Future<ProfileModel> updateProfile({
    required String name,
    required String email,
    required String phone,
  }) async {
    final trimmedPhone = phone.trim();

    final body = await apiClient.patch(
      '/profile/me',
      defaultErrorMessage: 'Failed to update profile',
      body: {
        'name': name.trim(),
        'email': email.trim().toLowerCase(),
        'phone': trimmedPhone.isEmpty ? null : trimmedPhone,
      },
    );

    final data = body['data'] as Map<String, dynamic>?;
    if (data == null) {
      throw const ApiException('Invalid profile response from server.');
    }

    return ProfileModel.fromJson(data);
  }

  Future<ProfileModel> uploadAvatar(String filePath) async {
    final body = await apiClient.multipartPost(
      '/profile/me/avatar',
      fileField: 'avatar',
      filePath: filePath,
      defaultErrorMessage: 'Failed to upload profile photo',
    );

    final data = body['data'] as Map<String, dynamic>?;
    if (data == null) {
      throw const ApiException('Invalid profile response from server.');
    }

    return ProfileModel.fromJson(data);
  }

  Future<ProfileModel> deleteAvatar() async {
    final body = await apiClient.delete(
      '/profile/me/avatar',
      defaultErrorMessage: 'Failed to remove profile photo',
    );

    final data = body['data'] as Map<String, dynamic>?;
    if (data == null) {
      throw const ApiException('Invalid profile response from server.');
    }

    return ProfileModel.fromJson(data);
  }
}
