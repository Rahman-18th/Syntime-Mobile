import 'package:flutter/material.dart';

import '../../../../app/app_routes.dart';
import '../../../../core/constants/app_colors.dart';
import '../../data/repositories/profile_repository.dart';
import '../widgets/profile_setting_widgets.dart';

class PersonalInformationPage extends StatefulWidget {
  const PersonalInformationPage({super.key});

  @override
  State<PersonalInformationPage> createState() =>
      _PersonalInformationPageState();
}

class _PersonalInformationPageState extends State<PersonalInformationPage> {
  static const ProfileRepository _repository = ProfileRepository();

  late String name;
  late String employeeId;
  late String position;
  late String department;
  late String company;
  late String workType;
  late String email;
  late String phone;
  late String location;

  @override
  void initState() {
    super.initState();

    final profile = _repository.getProfile();

    name = profile.name;
    employeeId = profile.employeeId;
    position = profile.position;
    department = profile.department;
    company = profile.company;
    workType = profile.workType;
    email = profile.email;
    phone = profile.phone;
    location = profile.location;
  }

  @override
  Widget build(BuildContext context) {
    return ProfileSettingsScaffold(
      title: 'Personal Information',
      children: [
        ProfileSectionCard(
          children: [
            CircleAvatar(
              radius: 42,
              backgroundColor: AppColors.primaryLight,
              child: const Icon(
                Icons.person_rounded,
                color: AppColors.primary,
                size: 48,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              name,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              position,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSoft,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        const ProfileSectionTitle(title: 'Employee Data'),
        ProfileSectionCard(
          children: [
            ProfileInfoTile(
              icon: Icons.badge_outlined,
              title: 'Employee ID',
              value: employeeId,
            ),
            const Divider(height: 1),
            ProfileInfoTile(
              icon: Icons.business_center_outlined,
              title: 'Position',
              value: position,
            ),
            const Divider(height: 1),
            ProfileInfoTile(
              icon: Icons.groups_outlined,
              title: 'Department',
              value: department,
            ),
            const Divider(height: 1),
            ProfileInfoTile(
              icon: Icons.apartment_outlined,
              title: 'Company',
              value: company,
            ),
            const Divider(height: 1),
            ProfileInfoTile(
              icon: Icons.work_outline_rounded,
              title: 'Work Type',
              value: workType,
            ),
          ],
        ),
        const SizedBox(height: 18),
        const ProfileSectionTitle(title: 'Contact'),
        ProfileSectionCard(
          children: [
            ProfileInfoTile(
              icon: Icons.email_outlined,
              title: 'Email',
              value: email,
            ),
            const Divider(height: 1),
            ProfileInfoTile(
              icon: Icons.phone_outlined,
              title: 'Phone',
              value: phone,
            ),
            const Divider(height: 1),
            ProfileInfoTile(
              icon: Icons.location_on_outlined,
              title: 'Location',
              value: location,
            ),
          ],
        ),
        const SizedBox(height: 20),
        ProfilePrimaryButton(
          label: 'Edit Information',
          icon: Icons.edit_outlined,
          onTap: _openEditPage,
        ),
      ],
    );
  }

  Future<void> _openEditPage() async {
    final result = await Navigator.of(context).pushNamed(
      AppRoutes.editPersonalInformation,
      arguments: <String, String>{
        'name': name,
        'employeeId': employeeId,
        'position': position,
        'department': department,
        'company': company,
        'workType': workType,
        'email': email,
        'phone': phone,
        'location': location,
      },
    );

    if (!mounted) return;

    if (result is! Map<String, String>) return;

    setState(() {
      name = result['name'] ?? name;
      employeeId = result['employeeId'] ?? employeeId;
      position = result['position'] ?? position;
      department = result['department'] ?? department;
      company = result['company'] ?? company;
      workType = result['workType'] ?? workType;
      email = result['email'] ?? email;
      phone = result['phone'] ?? phone;
      location = result['location'] ?? location;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Personal information updated.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}