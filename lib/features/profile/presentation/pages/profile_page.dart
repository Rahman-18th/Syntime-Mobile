import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../shared/widgets/app_surface_card.dart';
import '../../data/models/profile_model.dart';
import '../../data/repositories/profile_repository.dart';
import '../../../../app/app_routes.dart';
import '../../../auth/data/repositories/auth_repository.dart';

class ProfilePage extends StatefulWidget {
  final bool isActive;

  const ProfilePage({
    super.key,
    this.isActive = true,
  });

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
  bool _hasLoadedInitial = false;

  @override
  void initState() {
    super.initState();
    if (widget.isActive) {
      _hasLoadedInitial = true;
      _loadProfile();
    }
  }

  @override
  void didUpdateWidget(covariant ProfilePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !_hasLoadedInitial) {
      _hasLoadedInitial = true;
      _loadProfile();
    }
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
          title: Text(AppL10n.t(context, 'logout')),
          content: Text(
            AppL10n.t(context, 'logout_confirm'),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext)
                    .pop(false);
              },
              child: Text(AppL10n.t(context, 'cancel')),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext)
                    .pop(true);
              },
              child: Text(AppL10n.t(context, 'logout')),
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
      return const AppPageLoadingView();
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
                Text(AppL10n.t(context, 'retry')),
              ),
            ],
          ),
        ),
      );
    }

    final profile = _profile!;

    return RefreshIndicator(
      onRefresh: _loadProfile,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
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

          Text(
            AppL10n.t(context, 'settings'),
            style: const TextStyle(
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
                title: AppL10n.t(context, 'personal_info'),
                subtitle: AppL10n.t(context, 'personal_info_sub'),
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
                title: AppL10n.t(context, 'payslip'),
                subtitle: AppL10n.t(context, 'payslip_sub'),
                onTap: () {
                  Navigator.of(context).pushNamed(
                    AppRoutes.payslip,
                  );
                },
              ),
              _ProfileMenuItemData(
                icon: Icons.notifications_none_rounded,
                title: AppL10n.t(context, 'notifications'),
                subtitle: AppL10n.t(context, 'notifications_sub'),
                onTap: () {
                  Navigator.of(context).pushNamed(
                    AppRoutes.notifications,
                  );
                },
              ),
              _ProfileMenuItemData(
                icon: Icons.notifications_active_outlined,
                title: AppL10n.t(context, 'notification_settings'),
                subtitle: AppL10n.t(context, 'notification_settings_sub'),
                onTap: () {
                  Navigator.of(context).pushNamed(
                    AppRoutes.notificationSettings,
                  );
                },
              ),
              _ProfileMenuItemData(
                icon: Icons.lock_outline_rounded,
                title: AppL10n.t(context, 'security'),
                subtitle: AppL10n.t(context, 'security_sub'),
                onTap: () {
                  Navigator.of(context).pushNamed(
                    AppRoutes.security,
                  );
                },
              ),
              _ProfileMenuItemData(
                icon: Icons.language_rounded,
                title: AppL10n.t(context, 'language'),
                subtitle: AppLanguageController.displayName,
                onTap: () async {
                  await Navigator.of(context).pushNamed(
                    AppRoutes.language,
                  );
                  if (mounted) {
                    setState(() {});
                  }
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
      ),
    );
  }

  String _formatWorkType(
      String value,
      ) {
    switch (value.toLowerCase()) {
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
}

class _PageTitle extends StatelessWidget {
  const _PageTitle();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        AppL10n.t(context, 'profile_title'),
        style: const TextStyle(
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
            Color(0xFF0E885E),
            AppColors.primaryDark,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppRadius.hero),
        boxShadow: AppShadows.emeraldGlow,
      ),
      child: Column(
        children: [
          Container(
            width: 78,
            height: 78,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.9),
                width: 3,
              ),
            ),
            child: const Icon(
              Icons.person_rounded,
              color: Colors.white,
              size: 44,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            name,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 21,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            position,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.84),
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 13,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(AppRadius.pill),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.22),
              ),
            ),
            child: Text(
              employeeId,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w700,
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
          color: AppColors.dangerSoft.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: AppColors.danger.withValues(alpha: 0.25),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.logout_rounded,
              color: AppColors.danger,
            ),
            const SizedBox(width: 8),
            Text(
              AppL10n.t(context, 'logout'),
              style: const TextStyle(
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
    borderRadius: BorderRadius.circular(AppRadius.card),
    border: Border.all(color: AppColors.border),
    boxShadow: AppShadows.card,
  );
}