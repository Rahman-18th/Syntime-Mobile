import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../../../../core/theme/app_design_system.dart';
import '../../../../shared/widgets/app_design_widgets.dart';

class ModernAuthScaffold extends StatelessWidget {
  final Widget child;

  const ModernAuthScaffold({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: AppMeshBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                18,
                20,
                18,
                24 + bottomInset,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class AuthCard extends StatelessWidget {
  final Widget child;

  const AuthCard({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      variant: GlassCardVariant.light,
      borderRadius: AppRadius.hero,
      padding: const EdgeInsets.all(22),
      child: child,
    );
  }
}

class AuthBrandHeader extends StatelessWidget {
  const AuthBrandHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        GlassCard(
          variant: GlassCardVariant.light,
          borderRadius: 20,
          padding: const EdgeInsets.all(5),
          child: Container(
            height: 48,
            width: 48,
            decoration: BoxDecoration(
              gradient: AppColors.heroGradient,
              borderRadius: BorderRadius.circular(15),
              boxShadow: AppShadows.emeraldGlow,
            ),
            alignment: Alignment.center,
            child: const PhosphorIcon(
              PhosphorIconsDuotone.clockCountdown,
              color: Colors.white,
              size: 26,
              duotoneSecondaryOpacity: 0.35,
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'SynTime',
                style: AppTypography.titleLarge().copyWith(
                  fontSize: 22,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Smart Attendance App',
                style: AppTypography.caption(),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class AuthPageTitle extends StatelessWidget {
  final String title;
  final String subtitle;
  final String? badgeText;
  final PhosphorDuotoneIconData? badgeIcon;

  const AuthPageTitle({
    super.key,
    required this.title,
    required this.subtitle,
    this.badgeText,
    this.badgeIcon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (badgeText != null) ...[
          StatusChip(
            label: badgeText!,
            icon: badgeIcon ?? PhosphorIconsDuotone.shieldCheck,
            color: AppColors.primaryDark,
            backgroundColor: AppColors.primaryLight,
          ),
          const SizedBox(height: 14),
        ],
        Text(
          title,
          style: AppTypography.headline().copyWith(fontSize: 26),
        ),
        const SizedBox(height: 8),
        Text(
          subtitle,
          style: AppTypography.caption().copyWith(
            fontSize: 13,
            height: 1.5,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class AuthTextField extends StatelessWidget {
  final String label;
  final String hintText;
  final TextEditingController controller;
  final PhosphorDuotoneIconData icon;
  final PhosphorDuotoneIconData? labelIcon;
  final TextInputType? keyboardType;
  final bool obscureText;
  final Widget? suffixIcon;
  final ValueChanged<String>? onChanged;

  const AuthTextField({
    super.key,
    required this.label,
    required this.hintText,
    required this.controller,
    required this.icon,
    this.labelIcon,
    this.keyboardType,
    this.obscureText = false,
    this.suffixIcon,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return InputField(
      label: label,
      hintText: hintText,
      controller: controller,
      labelIcon: labelIcon ?? icon,
      prefixIcon: icon,
      keyboardType: keyboardType,
      obscureText: obscureText,
      suffixIcon: suffixIcon,
      onChanged: onChanged,
    );
  }
}

class AuthInlineErrorBanner extends StatelessWidget {
  final String message;
  final VoidCallback? onDismiss;

  const AuthInlineErrorBanner({
    super.key,
    required this.message,
    this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.dangerSoft.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(
          color: AppColors.danger.withValues(alpha: 0.30),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const PhosphorIcon(
            PhosphorIconsDuotone.warningCircle,
            color: AppColors.danger,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: AppTypography.caption(color: AppColors.danger).copyWith(
                fontWeight: FontWeight.w700,
                height: 1.35,
              ),
            ),
          ),
          if (onDismiss != null) ...[
            const SizedBox(width: 6),
            InkWell(
              borderRadius: BorderRadius.circular(999),
              onTap: onDismiss,
              child: const Padding(
                padding: EdgeInsets.all(4),
                child: PhosphorIcon(
                  PhosphorIconsDuotone.x,
                  color: AppColors.danger,
                  size: 16,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class PrimaryGradientButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final PhosphorDuotoneIconData? icon;
  final bool isLoading;

  const PrimaryGradientButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return PrimaryButton(
      label: text,
      icon: icon,
      isLoading: isLoading,
      onPressed: onPressed,
    );
  }
}

class AuthBackButton extends StatelessWidget {
  const AuthBackButton({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppGlassBackButton();
  }
}

class AuthDivider extends StatelessWidget {
  const AuthDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(
          child: Divider(
            color: AppColors.border,
            thickness: 1,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Text(
            'or',
            style: AppTypography.caption(),
          ),
        ),
        const Expanded(
          child: Divider(
            color: AppColors.border,
            thickness: 1,
          ),
        ),
      ],
    );
  }
}

class SocialAuthButton extends StatelessWidget {
  final VoidCallback onTap;

  const SocialAuthButton({
    super.key,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(AppRadius.md),
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 52,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/icons/google_logo.png',
              width: 20,
              height: 20,
              fit: BoxFit.contain,
            ),
            const SizedBox(width: 10),
            Text(
              'Continue with Google',
              style: AppTypography.bodyBold(),
            ),
          ],
        ),
      ),
    );
  }
}

class AuthIllustrationBadge extends StatelessWidget {
  final PhosphorDuotoneIconData icon;

  const AuthIllustrationBadge({
    super.key,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: GlassCard(
        variant: GlassCardVariant.light,
        borderRadius: 34,
        padding: const EdgeInsets.all(14),
        child: Container(
          width: 88,
          height: 88,
          decoration: BoxDecoration(
            color: AppColors.primaryLight,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: AppColors.primary.withValues(alpha: 0.18),
            ),
          ),
          alignment: Alignment.center,
          child: PhosphorIcon(
            icon,
            color: AppColors.primaryDark,
            size: 44,
            duotoneSecondaryOpacity: 0.30,
          ),
        ),
      ),
    );
  }
}
