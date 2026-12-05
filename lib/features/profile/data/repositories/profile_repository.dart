import '../models/profile_model.dart';
import '../sources/profile_remote_source.dart';

class ProfileRepository {
  final ProfileRemoteSource source;

  const ProfileRepository({
    this.source = const ProfileRemoteSource(),
  });

  Future<ProfileModel> getProfile() {
    return source.getProfile();
  }

  Future<ProfileModel> updateProfile({
    required String name,
    required String email,
    required String phone,
  }) {
    return source.updateProfile(
      name: name,
      email: email,
      phone: phone,
    );
  }

  Future<ProfileModel> uploadAvatar(String filePath) {
    return source.uploadAvatar(filePath);
  }

  Future<ProfileModel> deleteAvatar() {
    return source.deleteAvatar();
  }
}
