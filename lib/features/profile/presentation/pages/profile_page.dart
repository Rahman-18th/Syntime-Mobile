import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../data/models/profile_model.dart';
import '../../data/repositories/profile_repository.dart';
import '../../../../app/app_routes.dart';
import '../../../auth/data/repositories/auth_repository.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() =>
      _ProfilePageState();
}

class _ProfilePageState
    extends State<ProfilePage> {
  final ProfileRepository _repository =
  const ProfileRepository();

  final AuthRepository _authRepository =
  const AuthRepository();

  ProfileModel? _profile;
  String? _errorMessage;
  bool _isLoading = true;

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
        _profile = profile;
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

  Future<void> _handleLogout() async {
    final confirmed =
    await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Logout'),
          content: const Text(
            'Are you sure you want to logout?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext)
                    .pop(false);
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext)
                    .pop(true);
              },
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) {
      return;
    }

    await _authRepository.logout();

    if (!mounted) return;

    Navigator.of(context)
        .pushNamedAndRemoveUntil(
      AppRoutes.login,
          (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding:
          const EdgeInsets.all(24),
          child: Column(
            mainAxisSize:
            MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                size: 48,
                color: AppColors.danger,
              ),
              const SizedBox(height: 12),
              Text(
                _errorMessage!,
                textAlign:
                TextAlign.center,
                style: const TextStyle(
                  color:
                  AppColors.textDark,
                  fontWeight:
                  FontWeight.w700,
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _loadProfile,
                child:
                const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    final profile = _profile!;

    return SingleChildScrollView(
      padding:
      const EdgeInsets.fromLTRB(
        12,
        18,
        12,
        120,
      ),
      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          const _PageTitle(),

          const SizedBox(height: 22),

          _ProfileHeaderCard(
            name: profile.name,
            employeeId:
            profile.employeeId,
            position:
            profile.position,
          ),

          const SizedBox(height: 12),

          _CompanyInfoCard(
            company:
            profile.company,
            department:
            profile.department,
            workType:
            _formatWorkType(
              profile.workType,
            ),
            location:
            profile.location,
          ),

          const SizedBox(height: 12),

          _ContactInfoCard(
            email: profile.email,
            phone: profile.phone,
          ),

          const SizedBox(height: 18),

          const Text(
            'Settings',
            style: TextStyle(
              fontSize: 20,
              fontWeight:
              FontWeight.w900,
              color:
              AppColors.textDark,
            ),
          ),

          const SizedBox(height: 14),

          _MenuCard(
            items: [
              _ProfileMenuItemData(
                icon: Icons.person_outline_rounded,
                title: 'Personal Information',
                subtitle: 'View and manage your personal data',
                onTap: () async {
                  await Navigator.of(context).pushNamed(
                    AppRoutes.personalInformation,
                  );

                  if (!mounted) return;

                  await _loadProfile();
                },
              ),
              _ProfileMenuItemData(
                icon: Icons.payments_outlined,
                title: 'Payslip',
                subtitle: 'View your salary and payslip history',
                onTap: () {
                  Navigator.of(context).pushNamed(
                    AppRoutes.payslip,
                  );
                },
              ),
              _ProfileMenuItemData(
                icon: Icons.notifications_none_rounded,
                title: 'Notifications',
                subtitle: 'View your latest notifications',
                onTap: () {
                  Navigator.of(context).pushNamed(
                    AppRoutes.notifications,
                  );
                },
              ),
              _ProfileMenuItemData(
                icon: Icons.notifications_active_outlined,
                title: 'Notification Settings',
                subtitle: 'Manage attendance reminder',
                onTap: () {
                  Navigator.of(context).pushNamed(
                    AppRoutes.notificationSettings,
                  );
                },
              ),
              _ProfileMenuItemData(
                icon: Icons.lock_outline_rounded,
                title: 'Security',
                subtitle: 'Password and account security',
                onTap: () {
                  Navigator.of(context).pushNamed(
                    AppRoutes.security,
                  );
                },
              ),
              _ProfileMenuItemData(
                icon: Icons.language_rounded,
                title: 'Language',
                subtitle: 'English',
                onTap: () {
                  Navigator.of(context).pushNamed(
                    AppRoutes.language,
                  );
                },
              ),
            ],
          ),

          const SizedBox(height: 16),

          _LogoutButton(
            onTap: _handleLogout,
          ),
        ],
      ),
    );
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

      case 'internship':
        return 'Internship';

      default:
        return value;
    }
  }
}

class _PageTitle extends StatelessWidget {
  const _PageTitle();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(
        'Profile',
        style: TextStyle(
          fontSize: 21,
          fontWeight: FontWeight.w900,
          color: AppColors.textDark,
        ),
      ),
    );
  }
}

class _ProfileHeaderCard extends StatelessWidget {
  final String name;
  final String employeeId;
  final String position;

  const _ProfileHeaderCard({
    required this.name,
    required this.employeeId,
    required this.position,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF70A18D),
            AppColors.primaryDark,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.28),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 86,
            height: 86,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white,
                width: 4,
              ),
            ),
            child: const Icon(
              Icons.person_rounded,
              color: Colors.white,
              size: 52,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            name,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            position,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.82),
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 8,
            ),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Text(
              employeeId,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CompanyInfoCard extends StatelessWidget {
  final String company;
  final String department;
  final String workType;
  final String location;

  const _CompanyInfoCard({
    required this.company,
    required this.department,
    required this.workType,
    required this.location,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: _cardDecoration(),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _InfoItem(
                  label: 'Company',
                  value: company,
                  icon: Icons.business_rounded,
                ),
              ),
              Expanded(
                child: _InfoItem(
                  label: 'Department',
                  value: department,
                  icon: Icons.groups_rounded,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: _InfoItem(
                  label: 'Work Type',
                  value: workType,
                  icon: Icons.badge_rounded,
                ),
              ),
              Expanded(
                child: _InfoItem(
                  label: 'Location',
                  value: location,
                  icon: Icons.location_on_rounded,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ContactInfoCard extends StatelessWidget {
  final String email;
  final String phone;

  const _ContactInfoCard({
    required this.email,
    required this.phone,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: _cardDecoration(),
      child: Column(
        children: [
          _ContactRow(
            icon: Icons.email_outlined,
            title: 'Email',
            value: email,
          ),
          const Divider(height: 24),
          _ContactRow(
            icon: Icons.phone_outlined,
            title: 'Phone',
            value: phone,
          ),
        ],
      ),
    );
  }
}

class _InfoItem extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _InfoItem({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CircleAvatar(
          radius: 17,
          backgroundColor: AppColors.primaryLight,
          child: Icon(
            icon,
            color: AppColors.primary,
            size: 18,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textSoft,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textDark,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ContactRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _ContactRow({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CircleAvatar(
          radius: 18,
          backgroundColor: AppColors.primaryLight,
          child: Icon(
            icon,
            color: AppColors.primary,
            size: 18,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSoft,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textDark,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MenuCard extends StatelessWidget {
  final List<_ProfileMenuItemData> items;

  const _MenuCard({
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: _cardDecoration(),
      child: Column(
        children: [
          for (int index = 0; index < items.length; index++) ...[
            _MenuItem(data: items[index]),
            if (index != items.length - 1)
              const Divider(
                height: 1,
                indent: 68,
                endIndent: 18,
              ),
          ],
        ],
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  final _ProfileMenuItemData data;

  const _MenuItem({
    required this.data,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: data.onTap,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: AppColors.primaryLight,
              child: Icon(
                data.icon,
                color: AppColors.primary,
                size: 19,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    data.title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    data.subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSoft,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}

class _LogoutButton extends StatelessWidget {
  final VoidCallback onTap;

  const _LogoutButton({
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF1F2),
          borderRadius: BorderRadius.circular(18),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.logout_rounded,
              color: AppColors.danger,
            ),
            SizedBox(width: 8),
            Text(
              'Logout',
              style: TextStyle(
                color: AppColors.danger,
                fontSize: 15,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileMenuItemData {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ProfileMenuItemData({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });
}

BoxDecoration _cardDecoration() {
  return BoxDecoration(
    color: AppColors.surface,
    borderRadius: BorderRadius.circular(12),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withValues(alpha: 0.04),
        blurRadius: 16,
        offset: const Offset(0, 8),
      ),
    ],
  );
}