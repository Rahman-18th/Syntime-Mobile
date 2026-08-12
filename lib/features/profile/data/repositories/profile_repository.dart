import '../models/profile_model.dart';
import '../sources/profile_dummy_source.dart';

class ProfileRepository {
  final ProfileDummySource source;

  const ProfileRepository({
    this.source = const ProfileDummySource(),
  });

  ProfileModel getProfile() {
    return source.getProfile();
  }
}