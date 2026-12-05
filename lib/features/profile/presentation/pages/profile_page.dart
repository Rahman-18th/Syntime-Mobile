import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../../../../app/app_routes.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_design_system.dart';
import '../../../../shared/widgets/app_design_widgets.dart';
import '../../../auth/data/repositories/auth_repository.dart';
import '../../data/models/profile_model.dart';
import '../../data/repositories/profile_repository.dart';

class ProfilePage extends StatefulWidget {
  final bool isActive;
  final VoidCallback? onProfileChanged;

  const ProfilePage({
    super.key,
    this.isActive = true,
    this.onProfileChanged,
  });

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final ProfileRepository _repository = const ProfileRepository();
  final AuthRepository _authRepository = const AuthRepository();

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
      final profile = await _repository.getProfile();

      if (!mounted) return;

      setState(() {
        _profile = profile;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _errorMessage = error.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  Future<void> _handleLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Row(
            children: [
              const IconChip(
                icon: PhosphorIconsDuotone.signOut,
                color: AppColors.danger,
                backgroundColor: AppColors.dangerSoft,
                size: 36,
                iconSize: 18,
                borderRadius: 12,
              ),
              const SizedBox(width: 10),
              Text(
                AppL10n.t(context, 'logout'),
                style: AppTypography.titleMedium(),
              ),
            ],
          ),
          content: Text(
            AppL10n.t(context, 'logout_confirm'),
            style: AppTypography.body(),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: Text(AppL10n.t(context, 'cancel')),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.danger,
                minimumSize: const Size(88, 42),
              ),
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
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

    Navigator.of(context).pushNamedAndRemoveUntil(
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
      return ErrorState(
        message: _errorMessage!,
        retryLabel: AppL10n.t(context, 'retry'),
        onRetry: _loadProfile,
      );
    }

    final profile = _profile!;

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: _loadProfile,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          16,
          16,
          16,
          AppSpacing.navClearance,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _PageTitle(),
            const SizedBox(height: 16),
            _ProfileHeaderCard(
              name: profile.name,
              employeeId: profile.employeeId,
              position: profile.position,
              avatarUrl: profile.avatarUrl,
              onAvatarTap: () async {
                await Navigator.of(context).pushNamed(
                  AppRoutes.personalInformation,
                );

                if (!mounted) return;
                await _loadProfile();
                widget.onProfileChanged?.call();
              },
            ),
            const SizedBox(height: 12),
            _CompanyInfoCard(
              company: profile.company,
              department: profile.department,
              workType: _formatWorkType(profile.workType),
              location: profile.location,
            ),
            const SizedBox(height: 12),
            _ContactInfoCard(
              email: profile.email,
              phone: profile.phone,
            ),
            const SizedBox(height: 20),
            SectionHeader(
              icon: PhosphorIconsDuotone.gearSix,
              title: AppL10n.t(context, 'settings'),
            ),
            const SizedBox(height: 12),
            _MenuCard(
              items: [
                _ProfileMenuItemData(
                  icon: PhosphorIconsDuotone.userCircle,
                  color: AppColors.primaryDark,
                  softColor: AppColors.primaryLight,
                  title: AppL10n.t(context, 'personal_info'),
                  subtitle: AppL10n.t(context, 'personal_info_sub'),
                  onTap: () async {
                    await Navigator.of(context).pushNamed(
                      AppRoutes.personalInformation,
                    );

                    if (!mounted) return;
                    await _loadProfile();
                    widget.onProfileChanged?.call();
                  },
                ),
                _ProfileMenuItemData(
                  icon: PhosphorIconsDuotone.wallet,
                  color: AppColors.purple,
                  softColor: AppColors.purpleSoft,
                  title: AppL10n.t(context, 'payslip'),
                  subtitle: AppL10n.t(context, 'payslip_sub'),
                  onTap: () {
                    Navigator.of(context).pushNamed(
                      AppRoutes.payslip,
                    );
                  },
                ),
                _ProfileMenuItemData(
                  icon: PhosphorIconsDuotone.bellRinging,
                  color: AppColors.info,
                  softColor: AppColors.infoSoft,
                  title: AppL10n.t(context, 'notifications'),
                  subtitle: AppL10n.t(context, 'notifications_sub'),
                  onTap: () {
                    Navigator.of(context).pushNamed(
                      AppRoutes.notifications,
                    );
                  },
                ),
                _ProfileMenuItemData(
                  icon: PhosphorIconsDuotone.slidersHorizontal,
                  color: AppColors.warning,
                  softColor: AppColors.warningSoft,
                  title: AppL10n.t(context, 'notification_settings'),
                  subtitle: AppL10n.t(context, 'notification_settings_sub'),
                  onTap: () {
                    Navigator.of(context).pushNamed(
                      AppRoutes.notificationSettings,
                    );
                  },
                ),
                _ProfileMenuItemData(
                  icon: PhosphorIconsDuotone.shieldCheck,
                  color: AppColors.primaryDark,
                  softColor: AppColors.primaryLight,
                  title: AppL10n.t(context, 'security'),
                  subtitle: AppL10n.t(context, 'security_sub'),
                  trailingBadge: 'Protected',
                  onTap: () {
                    Navigator.of(context).pushNamed(
                      AppRoutes.security,
                    );
                  },
                ),
                _ProfileMenuItemData(
                  icon: PhosphorIconsDuotone.translate,
                  color: AppColors.info,
                  softColor: AppColors.infoSoft,
                  title: AppL10n.t(context, 'language'),
                  subtitle: AppLanguageController.displayName,
                  trailingBadge:
                      AppLanguageController.currentCode.value.toUpperCase(),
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

  String _formatWorkType(String value) {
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
    return Row(
      children: [
        const IconChip(
          icon: PhosphorIconsDuotone.userCircle,
          size: 42,
          iconSize: 21,
          borderRadius: 14,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            AppL10n.t(context, 'profile_title'),
            style: AppTypography.titleLarge(),
          ),
        ),
      ],
    );
  }
}

class _ProfileHeaderCard extends StatelessWidget {
  final String name;
  final String employeeId;
  final String position;
  final String? avatarUrl;
  final VoidCallback? onAvatarTap;

  const _ProfileHeaderCard({
    required this.name,
    required this.employeeId,
    required this.position,
    this.avatarUrl,
    this.onAvatarTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: AppColors.heroGradient,
        borderRadius: BorderRadius.circular(AppRadius.hero),
        boxShadow: AppShadows.emeraldGlow,
      ),
      child: Column(
        children: [
          GlassCard(
            variant: GlassCardVariant.emeraldHero,
            borderRadius: 999,
            padding: const EdgeInsets.all(5),
            child: AppUserAvatar(
              avatarUrl: avatarUrl,
              name: name,
              size: 74,
              isOnDarkHero: true,
              showEditBadge: true,
              onTap: onAvatarTap,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            name,
            textAlign: TextAlign.center,
            style: AppTypography.titleLarge(color: Colors.white).copyWith(
              fontSize: 21,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            position,
            textAlign: TextAlign.center,
            style: AppTypography.caption(
              color: Colors.white.withValues(alpha: 0.86),
            ).copyWith(fontSize: 13, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 12),
          GlassCard(
            variant: GlassCardVariant.emeraldHero,
            borderRadius: AppRadius.pill,
            padding: const EdgeInsets.symmetric(
              horizontal: 13,
              vertical: 7,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const PhosphorIcon(
                  PhosphorIconsDuotone.identificationBadge,
                  color: Colors.white,
                  size: 15,
                ),
                const SizedBox(width: 6),
                Text(
                  'Employee ID • $employeeId',
                  style: AppTypography.caption(color: Colors.white).copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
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
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _InfoItem(
                  label: 'Company',
                  value: company,
                  icon: PhosphorIconsDuotone.buildings,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _InfoItem(
                  label: 'Department',
                  value: department,
                  icon: PhosphorIconsDuotone.usersThree,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _InfoItem(
                  label: 'Work Type',
                  value: workType,
                  icon: PhosphorIconsDuotone.briefcase,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _InfoItem(
                  label: 'Location',
                  value: location,
                  icon: PhosphorIconsDuotone.mapPin,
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
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        children: [
          InfoRow(
            icon: PhosphorIconsDuotone.envelopeSimple,
            label: 'Email',
            value: email,
          ),
          const Divider(height: 1),
          InfoRow(
            icon: PhosphorIconsDuotone.phone,
            label: 'Phone',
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
  final PhosphorDuotoneIconData icon;

  const _InfoItem({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconChip(
          icon: icon,
          size: 36,
          iconSize: 18,
          borderRadius: 12,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.caption().copyWith(fontSize: 11),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.bodyBold().copyWith(fontSize: 13),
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
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        children: [
          for (int index = 0; index < items.length; index++) ...[
            _MenuItem(data: items[index]),
            if (index != items.length - 1)
              const Divider(
                height: 1,
                indent: 68,
                endIndent: 16,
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
        padding: const EdgeInsets.all(15),
        child: Row(
          children: [
            IconChip(
              icon: data.icon,
              color: data.color,
              backgroundColor: data.softColor,
              size: 40,
              iconSize: 20,
              borderRadius: 13,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    data.title,
                    style: AppTypography.bodyBold(),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    data.subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.caption().copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            if (data.trailingBadge != null) ...[
              const SizedBox(width: 8),
              StatusChip(
                label: data.trailingBadge!,
                color: AppColors.primaryDark,
                backgroundColor: AppColors.primaryLight,
              ),
            ],
            const SizedBox(width: 6),
            const PhosphorIcon(
              PhosphorIconsDuotone.caretRight,
              color: AppColors.textMuted,
              size: 18,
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
        constraints: const BoxConstraints(minHeight: 54),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.dangerSoft.withValues(alpha: 0.72),
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: AppColors.danger.withValues(alpha: 0.28),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const PhosphorIcon(
              PhosphorIconsDuotone.signOut,
              color: AppColors.danger,
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              AppL10n.t(context, 'logout'),
              style: AppTypography.bodyBold(color: AppColors.danger)
                  .copyWith(fontSize: 15),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileMenuItemData {
  final PhosphorDuotoneIconData icon;
  final Color color;
  final Color softColor;
  final String title;
  final String subtitle;
  final String? trailingBadge;
  final VoidCallback onTap;

  const _ProfileMenuItemData({
    required this.icon,
    required this.color,
    required this.softColor,
    required this.title,
    required this.subtitle,
    this.trailingBadge,
    required this.onTap,
  });
}
