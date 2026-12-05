import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../../../../core/theme/app_design_system.dart';
import '../../../../shared/widgets/app_design_widgets.dart';

class ProfileSettingsScaffold extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const ProfileSettingsScaffold({
    super.key,
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: AppMeshBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const AppGlassBackButton(),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.titleLarge(),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                ...children,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ProfileSectionCard extends StatelessWidget {
  final List<Widget> children;

  const ProfileSectionCard({
    super.key,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: children,
      ),
    );
  }
}

class ProfileInfoTile extends StatelessWidget {
  final PhosphorDuotoneIconData icon;
  final String title;
  final String value;
  final Color iconColor;
  final Color iconBgColor;
  final Widget? trailing;
  final VoidCallback? onTap;

  const ProfileInfoTile({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
    this.iconColor = AppColors.primaryDark,
    this.iconBgColor = AppColors.primaryLight,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InfoRow(
      icon: icon,
      label: title,
      value: value,
      iconColor: iconColor,
      iconBgColor: iconBgColor,
      trailing: trailing,
      onTap: onTap,
    );
  }
}

class ProfileSectionTitle extends StatelessWidget {
  final String title;
  final PhosphorDuotoneIconData? icon;

  const ProfileSectionTitle({
    super.key,
    required this.title,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 2, bottom: 10),
      child: Row(
        children: [
          if (icon != null) ...[
            PhosphorIcon(icon!, size: 16, color: AppColors.primaryDark),
            const SizedBox(width: 7),
          ],
          Text(
            title,
            style: AppTypography.titleMedium().copyWith(fontSize: 15),
          ),
        ],
      ),
    );
  }
}

class ProfilePrimaryButton extends StatelessWidget {
  final String label;
  final PhosphorDuotoneIconData icon;
  final VoidCallback onTap;
  final bool isLoading;

  const ProfilePrimaryButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return PrimaryButton(
      label: label,
      icon: icon,
      isLoading: isLoading,
      onPressed: onTap,
    );
  }
}
