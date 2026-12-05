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

class _PersonalInformationPageState
    extends State<PersonalInformationPage> {
  final ProfileRepository _repository =
  const ProfileRepository();

  String name = '';
  String employeeId = '';
  String position = '';
  String department = '';
  String company = '';
  String workType = '';
  String email = '';
  String phone = '';
  String location = '';

  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

Future<void> _loadProfile() async {
setState(() {
_isLoading = true;
_errorMessage = null;
});

try {
final profile =
await _repository.getProfile();

if (!mounted) return;

setState(() {
name = profile.name;
employeeId = profile.employeeId;
position = profile.position;
department = profile.department;
company = profile.company;
workType =
_formatWorkType(
profile.workType,
);
email = profile.email;
phone = profile.phone;
location = profile.location;

_isLoading = false;
});
} catch (error) {
if (!mounted) return;

setState(() {
_errorMessage = error
.toString()
.replaceFirst(
'Exception: ',
'',
);

_isLoading = false;
});
}
}

  String _formatWorkType(
      String value,
      ) {
    switch (value) {
      case 'full_time':
        return 'Full Time';

      case 'part_time':
        return 'Part Time';

      case 'contract':
        return 'Contract';

      case 'intern':
      case 'internship':
        return 'Internship';

      default:
        return value;
    }
  }

  Future<void> _openEditPage() async {
    final result =
    await Navigator.of(context).pushNamed(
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

    if (result == null) {
      return;
    }

    await _loadProfile();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Personal information updated.',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const ProfileSettingsScaffold(
        title: 'Personal Information',
        children: [
          SizedBox(height: 120),
          Center(
            child: CircularProgressIndicator(),
          ),
        ],
      );
    }

    if (_errorMessage != null) {
      return ProfileSettingsScaffold(
        title: 'Personal Information',
        children: [
          const SizedBox(height: 80),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.error_outline_rounded,
                  size: 48,
                  color: AppColors.danger,
                ),
                const SizedBox(height: 12),
                Text(
                  _errorMessage!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.textDark,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _loadProfile,
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ],
      );
    }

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

        const ProfileSectionTitle(
          title: 'Employee Data',
        ),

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

        const ProfileSectionTitle(
          title: 'Contact',
        ),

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
}
