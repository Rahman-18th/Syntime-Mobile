class ProfileModel {
  final String name;
  final String employeeId;
  final String company;
  final String department;
  final String position;
  final String workType;
  final String email;
  final String phone;
  final String location;

  const ProfileModel({
    required this.name,
    required this.employeeId,
    required this.company,
    required this.department,
    required this.position,
    required this.workType,
    required this.email,
    required this.phone,
    required this.location,
  });

  factory ProfileModel.fromJson(
      Map<String, dynamic> json,
      ) {
    return ProfileModel(
      name:
      json['name']?.toString() ?? '',
      employeeId:
      json['employeeId']?.toString() ?? '',
      company:
      json['company']?.toString() ?? '',
      department:
      json['department']?.toString() ?? '',
      position:
      json['position']?.toString() ?? '',
      workType:
      json['workType']?.toString() ?? '',
      email:
      json['email']?.toString() ?? '',
      phone:
      json['phone']?.toString() ?? '',
      location:
      json['location']?.toString() ?? '',
    );
  }
}