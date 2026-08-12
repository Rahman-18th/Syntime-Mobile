import '../models/profile_model.dart';

class ProfileDummySource {
  const ProfileDummySource();

  ProfileModel getProfile() {
    return const ProfileModel(
      name: 'Agus Jemabs',
      employeeId: 'EMP-2026001',
      company: 'Optik I See You Glasses',
      department: 'Product Team',
      position: 'Staff Office',
      workType: 'Full Time',
      email: 'agus.jemabs@syntime.app',
      phone: '+62 812 3456 7890',
      location: 'Jl. Sunan Ampel No.5, Sidamulya, Kedungmalang, Kec. Sumbang, Kabupaten Banyumas, Jawa Tengah 53124',
    );
  }
}