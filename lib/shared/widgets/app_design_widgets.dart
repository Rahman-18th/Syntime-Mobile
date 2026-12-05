import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../../core/config/api_config.dart';
import '../../core/theme/app_design_system.dart';
import '../../features/auth/data/sources/auth_local_source.dart';

/// Variants for Liquid Glass / Frosted Glass surfaces.
enum GlassCardVariant {
  light,
  emeraldHero,
  navPill,
}

/// Subtle emerald-teal gradient mesh backdrop so frosted glass surfaces refract soft green light.
class AppMeshBackground extends StatelessWidget {
  final Widget child;
  final bool showAccentOrbs;

  const AppMeshBackground({
    super.key,
    required this.child,
    this.showAccentOrbs = true,
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.meshTop,
            AppColors.meshMid,
            AppColors.meshBottom,
          ],
          stops: [0.0, 0.52, 1.0],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (showAccentOrbs) ...const [
            Positioned(
              top: -90,
              right: -70,
              child: _MeshOrb(
                size: 260,
                color: Color(0x2010B981),
              ),
            ),
            Positioned(
              top: 190,
              left: -100,
              child: _MeshOrb(
                size: 240,
                color: Color(0x1814B8A6),
              ),
            ),
            Positioned(
              bottom: -70,
              right: -40,
              child: _MeshOrb(
                size: 220,
                color: Color(0x16059669),
              ),
            ),
          ],
          child,
        ],
      ),
    );
  }
}

class _MeshOrb extends StatelessWidget {
  final double size;
  final Color color;

  const _MeshOrb({
    required this.size,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              color,
              color.withValues(alpha: 0),
            ],
          ),
        ),
      ),
    );
  }
}

/// Real frosted glass container using BackdropFilter + diagonal highlight + specular border.
class GlassCard extends StatelessWidget {
  final Widget child;
  final GlassCardVariant variant;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final double? blurSigma;
  final Color? borderColor;
  final VoidCallback? onTap;

  const GlassCard({
    super.key,
    required this.child,
    this.variant = GlassCardVariant.light,
    this.padding = const EdgeInsets.all(16),
    this.borderRadius = AppRadius.card,
    this.blurSigma,
    this.borderColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final double sigma = blurSigma ??
        switch (variant) {
          GlassCardVariant.light => AppGlass.lightBlur,
          GlassCardVariant.emeraldHero => AppGlass.heroBlur,
          GlassCardVariant.navPill => AppGlass.navBlur,
        };

    final Gradient fillGradient = switch (variant) {
      GlassCardVariant.light => LinearGradient(
          colors: [
            Colors.white.withValues(alpha: AppGlass.lightTopAlpha),
            Colors.white.withValues(alpha: AppGlass.lightBottomAlpha),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      GlassCardVariant.emeraldHero => LinearGradient(
          colors: [
            Colors.white.withValues(alpha: AppGlass.heroTopAlpha),
            Colors.white.withValues(alpha: AppGlass.heroBottomAlpha),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      GlassCardVariant.navPill => LinearGradient(
          colors: [
            Colors.white.withValues(alpha: 0.86),
            Colors.white.withValues(alpha: 0.76),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
    };

    final Color resolvedBorder = borderColor ??
        switch (variant) {
          GlassCardVariant.light =>
            Colors.white.withValues(alpha: AppGlass.lightBorderAlpha),
          GlassCardVariant.emeraldHero =>
            Colors.white.withValues(alpha: AppGlass.heroBorderAlpha),
          GlassCardVariant.navPill => Colors.white.withValues(alpha: 0.92),
        };

    final List<BoxShadow>? resolvedShadows = switch (variant) {
      GlassCardVariant.light => AppShadows.glass,
      GlassCardVariant.emeraldHero => null,
      GlassCardVariant.navPill => AppShadows.floatingNav,
    };

    final radius = BorderRadius.circular(borderRadius);

    Widget content = Container(
      padding: padding,
      decoration: BoxDecoration(
        gradient: fillGradient,
        borderRadius: radius,
        border: Border.all(
          color: resolvedBorder,
          width: variant == GlassCardVariant.emeraldHero ? 1.0 : 1.2,
        ),
      ),
      child: child,
    );

    if (onTap != null) {
      content = Material(
        color: Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: content,
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: resolvedShadows,
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
          child: content,
        ),
      ),
    );
  }
}

/// Clean opaque card for high-contrast dense lists, forms, and breakdowns.
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final Color? color;
  final Color? borderColor;
  final VoidCallback? onTap;

  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.borderRadius = AppRadius.card,
    this.color,
    this.borderColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius);
    final inner = Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? AppColors.surface,
        borderRadius: radius,
        border: Border.all(color: borderColor ?? AppColors.border),
        boxShadow: AppShadows.card,
      ),
      child: child,
    );

    if (onTap == null) {
      return inner;
    }

    return Material(
      color: Colors.transparent,
      borderRadius: radius,
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: inner,
      ),
    );
  }
}

/// Backward-compatible alias for solid cards used across features.
typedef AppSurfaceCard = AppCard;

/// Primary brand CTA with emerald gradient (`#10B981 -> #065F46`) and tactile press feedback.
class PrimaryButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final PhosphorDuotoneIconData? icon;
  final bool isLoading;
  final double height;
  final bool isSoftMuted;

  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.height = 52,
    this.isSoftMuted = false,
  });

  @override
  State<PrimaryButton> createState() => _PrimaryButtonState();
}

class _PrimaryButtonState extends State<PrimaryButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final disabled = widget.onPressed == null || widget.isLoading;

    return AnimatedScale(
      scale: _isPressed && !disabled ? 0.975 : 1.0,
      duration: const Duration(milliseconds: 110),
      curve: Curves.easeOut,
      child: Container(
        height: widget.height,
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: widget.isSoftMuted
              ? null
              : disabled
                  ? LinearGradient(
                      colors: [
                        AppColors.primary.withValues(alpha: 0.45),
                        AppColors.primaryDark.withValues(alpha: 0.45),
                      ],
                    )
                  : AppColors.brandGradient,
          color: widget.isSoftMuted ? AppColors.primaryLight : null,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: widget.isSoftMuted
              ? Border.all(
                  color: AppColors.primary.withValues(alpha: 0.24),
                )
              : null,
          boxShadow: widget.isSoftMuted || disabled
              ? null
              : AppShadows.emeraldGlow,
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadius.md),
            onHighlightChanged: (pressed) {
              if (_isPressed != pressed) {
                setState(() => _isPressed = pressed);
              }
            },
            onTap: disabled ? null : widget.onPressed,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (widget.isLoading) ...[
                    SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: widget.isSoftMuted
                            ? AppColors.primaryDark
                            : Colors.white,
                      ),
                    ),
                    const SizedBox(width: 10),
                  ] else if (widget.icon != null) ...[
                    PhosphorIcon(
                      widget.icon!,
                      color: widget.isSoftMuted
                          ? AppColors.primaryDark
                          : Colors.white,
                      size: 19,
                    ),
                    const SizedBox(width: 8),
                  ],
                  Flexible(
                    child: Text(
                      widget.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodyBold(
                        color: widget.isSoftMuted
                            ? AppColors.primaryDark
                            : Colors.white,
                      ).copyWith(fontSize: 15),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Consistent squircle icon badge using Phosphor Duotone icons.
class IconChip extends StatelessWidget {
  final PhosphorDuotoneIconData icon;
  final Color color;
  final Color backgroundColor;
  final double size;
  final double iconSize;
  final double borderRadius;
  final Color? borderColor;

  const IconChip({
    super.key,
    required this.icon,
    this.color = AppColors.primaryDark,
    this.backgroundColor = AppColors.primaryLight,
    this.size = 40,
    this.iconSize = 20,
    this.borderRadius = 13,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: borderColor ?? color.withValues(alpha: 0.14),
        ),
      ),
      alignment: Alignment.center,
      child: PhosphorIcon(
        icon,
        color: color,
        size: iconSize,
        duotoneSecondaryOpacity: 0.28,
      ),
    );
  }
}

typedef AppIconBadge = IconChip;

/// Semantic pill badge with Phosphor Duotone icon and soft tinted background.
class StatusChip extends StatelessWidget {
  final String label;
  final Color color;
  final Color backgroundColor;
  final PhosphorDuotoneIconData? icon;

  const StatusChip({
    super.key,
    required this.label,
    required this.color,
    required this.backgroundColor,
    this.icon,
  });

  factory StatusChip.forStatus(String status, {Key? key}) {
    return StatusChip(
      key: key,
      label: status,
      color: AppColors.statusColor(status),
      backgroundColor: AppColors.statusSoftColor(status),
      icon: statusIcon(status),
    );
  }

  static PhosphorDuotoneIconData statusIcon(String status) {
    switch (status.trim().toLowerCase()) {
      case 'present':
      case 'approved':
      case 'published':
        return PhosphorIconsDuotone.checkCircle;
      case 'late':
        return PhosphorIconsDuotone.clock;
      case 'pending':
      case 'draft':
        return PhosphorIconsDuotone.hourglassHigh;
      case 'leave':
        return PhosphorIconsDuotone.calendarBlank;
      case 'permission':
        return PhosphorIconsDuotone.fileText;
      case 'overtime':
      case 'payroll':
        return PhosphorIconsDuotone.lightning;
      case 'absent':
      case 'rejected':
        return PhosphorIconsDuotone.xCircle;
      case 'off':
      case 'off day':
      case 'holiday':
        return PhosphorIconsDuotone.moonStars;
      case 'scheduled':
        return PhosphorIconsDuotone.calendarCheck;
      default:
        return PhosphorIconsDuotone.circle;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: color.withValues(alpha: 0.18)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            PhosphorIcon(icon!, size: 13, color: color),
            const SizedBox(width: 5),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.caption(color: color).copyWith(
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

typedef AppStatusBadge = StatusChip;

/// Compact metric card with IconChip, tabular numeral value, and single-line label.
class StatTile extends StatelessWidget {
  final PhosphorDuotoneIconData icon;
  final String value;
  final String label;
  final Color color;
  final Color softColor;
  final bool elevatedCard;

  const StatTile({
    super.key,
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
    required this.softColor,
    this.elevatedCard = true,
  });

  @override
  Widget build(BuildContext context) {
    final child = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconChip(
          icon: icon,
          color: color,
          backgroundColor: softColor,
          size: 32,
          iconSize: 16,
          borderRadius: 11,
        ),
        const SizedBox(height: 7),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            style: AppTypography.tabular(
              size: 17,
              weight: FontWeight.w800,
              color: AppColors.textDark,
            ),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: AppTypography.caption(color: AppColors.textSoft).copyWith(
            fontSize: 10.5,
          ),
        ),
      ],
    );

    if (!elevatedCard) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 6),
        decoration: BoxDecoration(
          color: AppColors.surfaceAlt,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: AppColors.border),
        ),
        child: child,
      );
    }

    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
      borderRadius: 18,
      child: child,
    );
  }
}

/// Consistent section header pairing an IconChip, bold title, and optional action pill.
class SectionHeader extends StatelessWidget {
  final PhosphorDuotoneIconData? icon;
  final Color iconColor;
  final Color iconBgColor;
  final String title;
  final String actionLabel;
  final VoidCallback? onActionTap;

  const SectionHeader({
    super.key,
    this.icon,
    this.iconColor = AppColors.primaryDark,
    this.iconBgColor = AppColors.primaryLight,
    required this.title,
    this.actionLabel = '',
    this.onActionTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (icon != null) ...[
          IconChip(
            icon: icon!,
            color: iconColor,
            backgroundColor: iconBgColor,
            size: 30,
            iconSize: 16,
            borderRadius: 10,
          ),
          const SizedBox(width: 9),
        ],
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.titleMedium(),
          ),
        ),
        if (actionLabel.isNotEmpty) ...[
          const SizedBox(width: 8),
          onActionTap != null
              ? InkWell(
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  onTap: onActionTap,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                    child: Text(
                      actionLabel,
                      style: AppTypography.caption(
                        color: AppColors.primaryDark,
                      ).copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                )
              : Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  child: Text(
                    actionLabel,
                    style: AppTypography.caption(
                      color: AppColors.primaryDark,
                    ).copyWith(fontSize: 11, fontWeight: FontWeight.w700),
                  ),
                ),
        ],
      ],
    );
  }
}

/// Standard icon + label + value info row for schedules, profile, and summaries.
class InfoRow extends StatelessWidget {
  final PhosphorDuotoneIconData icon;
  final String label;
  final String value;
  final Color iconColor;
  final Color iconBgColor;
  final Widget? trailing;
  final VoidCallback? onTap;

  const InfoRow({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.iconColor = AppColors.primaryDark,
    this.iconBgColor = AppColors.primaryLight,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final row = Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          IconChip(
            icon: icon,
            color: iconColor,
            backgroundColor: iconBgColor,
            size: 38,
            iconSize: 19,
            borderRadius: 12,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppTypography.caption(),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: AppTypography.bodyBold(),
                ),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );

    if (onTap == null) return row;

    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: row,
    );
  }
}

/// Labelled text input with iconized field header + crisp emerald focus state.
class InputField extends StatelessWidget {
  final String label;
  final String hintText;
  final TextEditingController controller;
  final PhosphorDuotoneIconData labelIcon;
  final PhosphorDuotoneIconData prefixIcon;
  final TextInputType? keyboardType;
  final bool obscureText;
  final Widget? suffixIcon;
  final int maxLines;
  final ValueChanged<String>? onChanged;

  const InputField({
    super.key,
    required this.label,
    required this.hintText,
    required this.controller,
    required this.labelIcon,
    required this.prefixIcon,
    this.keyboardType,
    this.obscureText = false,
    this.suffixIcon,
    this.maxLines = 1,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            PhosphorIcon(
              labelIcon,
              size: 15,
              color: AppColors.primaryDark,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                style: AppTypography.caption(color: AppColors.textDark)
                    .copyWith(fontSize: 13, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          obscureText: obscureText,
          maxLines: maxLines,
          onChanged: onChanged,
          style: AppTypography.bodyBold(),
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: AppTypography.caption(color: AppColors.textMuted)
                .copyWith(fontSize: 13, fontWeight: FontWeight.w500),
            prefixIcon: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: PhosphorIcon(
                prefixIcon,
                color: AppColors.primary,
                size: 20,
              ),
            ),
            prefixIconConstraints: const BoxConstraints(
              minWidth: 44,
              minHeight: 48,
            ),
            suffixIcon: suffixIcon,
            filled: true,
            fillColor: AppColors.surface,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 15,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.md),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.md),
              borderSide: const BorderSide(
                color: AppColors.primary,
                width: 1.6,
              ),
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
          ),
        ),
      ],
    );
  }
}

/// Frosted back button (>= 48x48 touch target) for detail/auth pages.
class AppGlassBackButton extends StatelessWidget {
  final VoidCallback? onTap;

  const AppGlassBackButton({super.key, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      variant: GlassCardVariant.light,
      borderRadius: AppRadius.md,
      padding: EdgeInsets.zero,
      onTap: onTap ?? () => Navigator.of(context).pop(),
      child: const SizedBox(
        width: 48,
        height: 48,
        child: Center(
          child: PhosphorIcon(
            PhosphorIconsDuotone.arrowLeft,
            color: AppColors.textDark,
            size: 20,
          ),
        ),
      ),
    );
  }
}

/// Clean 3-step account recovery progress bar using Phosphor Duotone icons.
class AppAuthStepIndicator extends StatelessWidget {
  final int currentStep; // 1 = Email, 2 = OTP, 3 = Password

  const AppAuthStepIndicator({
    super.key,
    required this.currentStep,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _stepItem(
          step: 1,
          icon: PhosphorIconsDuotone.envelopeSimple,
          label: 'Email',
        ),
        _connector(isDone: currentStep > 1),
        _stepItem(
          step: 2,
          icon: PhosphorIconsDuotone.keyhole,
          label: 'OTP',
        ),
        _connector(isDone: currentStep > 2),
        _stepItem(
          step: 3,
          icon: PhosphorIconsDuotone.lockKey,
          label: 'Reset',
        ),
      ],
    );
  }

  Widget _stepItem({
    required int step,
    required PhosphorDuotoneIconData icon,
    required String label,
  }) {
    final isCompleted = currentStep > step;
    final isCurrent = currentStep == step;
    final active = isCompleted || isCurrent;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            gradient: isCompleted ? AppColors.brandGradient : null,
            color: isCompleted
                ? null
                : isCurrent
                    ? AppColors.primaryLight
                    : Colors.white.withValues(alpha: 0.72),
            shape: BoxShape.circle,
            border: Border.all(
              color: active ? AppColors.primary : AppColors.border,
              width: isCurrent ? 1.5 : 1,
            ),
          ),
          alignment: Alignment.center,
          child: PhosphorIcon(
            isCompleted ? PhosphorIconsDuotone.check : icon,
            size: 16,
            color: isCompleted
                ? Colors.white
                : isCurrent
                    ? AppColors.primaryDark
                    : AppColors.textMuted,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: AppTypography.caption(
            color: active ? AppColors.textDark : AppColors.textMuted,
          ).copyWith(fontWeight: isCurrent ? FontWeight.w800 : FontWeight.w600),
        ),
      ],
    );
  }

  Widget _connector({required bool isDone}) {
    return Expanded(
      child: Container(
        height: 2.5,
        margin: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          color: isDone ? AppColors.primary : AppColors.border,
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
      ),
    );
  }
}

/// Reusable empty state card with layered illustration badge.
class EmptyState extends StatelessWidget {
  final PhosphorDuotoneIconData icon;
  final String title;
  final String subtitle;
  final Color accentColor;
  final Color accentSoftColor;

  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle = '',
    this.accentColor = AppColors.primaryDark,
    this.accentSoftColor = AppColors.primaryLight,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 68,
            height: 68,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: accentSoftColor.withValues(alpha: 0.65),
              border: Border.all(color: accentColor.withValues(alpha: 0.16)),
            ),
            alignment: Alignment.center,
            child: PhosphorIcon(
              icon,
              color: accentColor,
              size: 30,
              duotoneSecondaryOpacity: 0.30,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppTypography.titleMedium(),
          ),
          if (subtitle.isNotEmpty) ...[
            const SizedBox(height: 5),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: AppTypography.caption(),
            ),
          ],
        ],
      ),
    );
  }
}

/// Reusable error card with Phosphor icon and retry button.
class ErrorState extends StatelessWidget {
  final String message;
  final String retryLabel;
  final VoidCallback onRetry;

  const ErrorState({
    super.key,
    required this.message,
    required this.onRetry,
    this.retryLabel = 'Retry',
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: AppCard(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const IconChip(
                icon: PhosphorIconsDuotone.warningCircle,
                color: AppColors.danger,
                backgroundColor: AppColors.dangerSoft,
                size: 56,
                iconSize: 28,
                borderRadius: 18,
              ),
              const SizedBox(height: 14),
              Text(
                message,
                textAlign: TextAlign.center,
                style: AppTypography.bodyBold(),
              ),
              const SizedBox(height: 18),
              PrimaryButton(
                label: retryLabel,
                icon: PhosphorIconsDuotone.arrowsClockwise,
                onPressed: onRetry,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shimmering skeleton screen shown while fetching initial screen payloads.
class AppPageLoadingView extends StatefulWidget {
  const AppPageLoadingView({super.key});

  @override
  State<AppPageLoadingView> createState() => _AppPageLoadingViewState();
}

class _AppPageLoadingViewState extends State<AppPageLoadingView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final alpha = 0.40 + (_controller.value * 0.45);
        final shimmerColor = Color.lerp(
          Colors.white.withValues(alpha: 0.55),
          AppColors.border,
          alpha,
        )!;

        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _box(width: 48, height: 48, radius: 999, color: shimmerColor),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _box(
                        width: 150,
                        height: 16,
                        radius: 8,
                        color: shimmerColor,
                      ),
                      const SizedBox(height: 8),
                      _box(
                        width: 110,
                        height: 12,
                        radius: 6,
                        color: shimmerColor,
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _box(
                width: double.infinity,
                height: 168,
                radius: AppRadius.hero,
                color: shimmerColor,
              ),
              const SizedBox(height: 16),
              _box(
                width: double.infinity,
                height: 92,
                radius: AppRadius.card,
                color: shimmerColor,
              ),
              const SizedBox(height: 16),
              _box(
                width: double.infinity,
                height: 120,
                radius: AppRadius.card,
                color: shimmerColor,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _box({
    required double width,
    required double height,
    required double radius,
    required Color color,
  }) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

/// Actions offered by [showAvatarActionSheet].
enum AvatarActionChoice {
  camera,
  gallery,
  remove,
}

/// Opens a clean bottom sheet for taking, picking, or removing a profile photo.
Future<AvatarActionChoice?> showAvatarActionSheet(
  BuildContext context, {
  required bool hasExistingPhoto,
}) {
  return showModalBottomSheet<AvatarActionChoice>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
          child: AppCard(
            borderRadius: 24,
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Profile Photo',
                  style: AppTypography.titleLarge().copyWith(fontSize: 18),
                ),
                const SizedBox(height: 4),
                Text(
                  'Choose a clear photo for your employee profile.',
                  style: AppTypography.caption(),
                ),
                const SizedBox(height: 14),
                _AvatarSheetTile(
                  icon: PhosphorIconsDuotone.camera,
                  color: AppColors.primaryDark,
                  softColor: AppColors.primaryLight,
                  title: 'Take Photo',
                  subtitle: 'Capture a new photo using camera',
                  onTap: () => Navigator.of(sheetContext)
                      .pop(AvatarActionChoice.camera),
                ),
                const SizedBox(height: 8),
                _AvatarSheetTile(
                  icon: PhosphorIconsDuotone.image,
                  color: AppColors.info,
                  softColor: AppColors.infoSoft,
                  title: 'Choose from Gallery',
                  subtitle: 'Select JPG or PNG image (max 5 MB)',
                  onTap: () => Navigator.of(sheetContext)
                      .pop(AvatarActionChoice.gallery),
                ),
                if (hasExistingPhoto) ...[
                  const SizedBox(height: 8),
                  _AvatarSheetTile(
                    icon: PhosphorIconsDuotone.trash,
                    color: AppColors.danger,
                    softColor: AppColors.dangerSoft,
                    title: 'Remove Photo',
                    subtitle: 'Reset profile picture to initials',
                    onTap: () => Navigator.of(sheetContext)
                        .pop(AvatarActionChoice.remove),
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    },
  );
}

class _AvatarSheetTile extends StatelessWidget {
  final PhosphorDuotoneIconData icon;
  final Color color;
  final Color softColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _AvatarSheetTile({
    required this.icon,
    required this.color,
    required this.softColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surfaceAlt,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            IconChip(
              icon: icon,
              color: color,
              backgroundColor: softColor,
              size: 42,
              iconSize: 20,
              borderRadius: 13,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTypography.bodyBold(
                      color: color == AppColors.danger
                          ? AppColors.danger
                          : AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: AppTypography.caption().copyWith(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const PhosphorIcon(
              PhosphorIconsDuotone.caretRight,
              size: 18,
              color: AppColors.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}

/// Authenticated user avatar with initials/icon fallback, camera edit badge, and upload spinner.
class AppUserAvatar extends StatefulWidget {
  final String? avatarUrl;
  final String name;
  final double size;
  final double? borderRadius;
  final bool isOnDarkHero;
  final bool isUploading;
  final bool showEditBadge;
  final VoidCallback? onTap;

  const AppUserAvatar({
    super.key,
    required this.avatarUrl,
    required this.name,
    this.size = 76,
    this.borderRadius,
    this.isOnDarkHero = false,
    this.isUploading = false,
    this.showEditBadge = false,
    this.onTap,
  });

  @override
  State<AppUserAvatar> createState() => _AppUserAvatarState();
}

class _AppUserAvatarState extends State<AppUserAvatar> {
  static const AuthLocalSource _authLocalSource = AuthLocalSource();

  String? _token;
  bool _tokenResolved = false;

  bool get _hasNetworkUrl =>
      widget.avatarUrl != null && widget.avatarUrl!.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    if (_hasNetworkUrl) {
      _loadToken();
    }
  }

  @override
  void didUpdateWidget(covariant AppUserAvatar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.avatarUrl != oldWidget.avatarUrl && _hasNetworkUrl) {
      _loadToken();
    }
  }

  Future<void> _loadToken() async {
    try {
      final token = await _authLocalSource.getToken();
      if (!mounted) return;
      setState(() {
        _token = token;
        _tokenResolved = true;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _token = null;
        _tokenResolved = true;
      });
    }
  }

  String get _initial {
    final trimmed = widget.name.trim();
    if (trimmed.isEmpty) return '';
    return trimmed.substring(0, 1).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final isCircular = widget.borderRadius == null;
    final resolvedRadius = BorderRadius.circular(
      widget.borderRadius ?? widget.size,
    );

    Widget avatarBody;
    if (_hasNetworkUrl && _tokenResolved) {
      final fullUrl = ApiConfig.resolveApiUrl(widget.avatarUrl!);
      final headers = (_token != null && _token!.isNotEmpty)
          ? <String, String>{'Authorization': 'Bearer $_token'}
          : null;

      avatarBody = Image.network(
        fullUrl,
        key: ValueKey<String>(fullUrl),
        headers: headers,
        width: widget.size,
        height: widget.size,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _buildFallback(),
      );
    } else {
      avatarBody = _buildFallback();
    }

    Widget framed = Container(
      width: widget.size,
      height: widget.size,
      decoration: BoxDecoration(
        shape: isCircular ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: isCircular ? null : resolvedRadius,
        border: Border.all(
          color: widget.isOnDarkHero
              ? Colors.white.withValues(alpha: 0.80)
              : AppColors.primary.withValues(alpha: 0.22),
          width: widget.isOnDarkHero ? 2.0 : 1.5,
        ),
      ),
      child: isCircular
          ? ClipOval(child: avatarBody)
          : ClipRRect(
              borderRadius: BorderRadius.circular(widget.borderRadius! - 1.5),
              child: avatarBody,
            ),
    );

    if (widget.isUploading) {
      framed = Stack(
        alignment: Alignment.center,
        children: [
          framed,
          Container(
            width: widget.size,
            height: widget.size,
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.36),
              shape: isCircular ? BoxShape.circle : BoxShape.rectangle,
              borderRadius: isCircular ? null : resolvedRadius,
            ),
            alignment: Alignment.center,
            child: SizedBox(
              width: widget.size * 0.34,
              height: widget.size * 0.34,
              child: const CircularProgressIndicator(
                strokeWidth: 2.4,
                color: Colors.white,
              ),
            ),
          ),
        ],
      );
    }

    if (widget.showEditBadge) {
      final badgeSize = (widget.size * 0.34).clamp(26.0, 32.0);
      framed = Stack(
        clipBehavior: Clip.none,
        children: [
          framed,
          Positioned(
            right: -2,
            bottom: -2,
            child: Container(
              width: badgeSize,
              height: badgeSize,
              decoration: BoxDecoration(
                gradient: AppColors.brandGradient,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
                boxShadow: AppShadows.card,
              ),
              alignment: Alignment.center,
              child: PhosphorIcon(
                PhosphorIconsDuotone.camera,
                color: Colors.white,
                size: badgeSize * 0.52,
              ),
            ),
          ),
        ],
      );
    }

    if (widget.onTap == null) {
      return framed;
    }

    return GestureDetector(
      onTap: widget.onTap,
      behavior: HitTestBehavior.opaque,
      child: framed,
    );
  }

  Widget _buildFallback() {
    final bgColor = widget.isOnDarkHero
        ? Colors.white.withValues(alpha: 0.18)
        : AppColors.primaryLight;
    final fgColor =
        widget.isOnDarkHero ? Colors.white : AppColors.primaryDark;

    return Container(
      width: widget.size,
      height: widget.size,
      color: bgColor,
      alignment: Alignment.center,
      child: _initial.isNotEmpty
          ? Text(
              _initial,
              style: AppTypography.titleLarge(color: fgColor).copyWith(
                fontSize: widget.size * 0.38,
                fontWeight: FontWeight.w800,
              ),
            )
          : PhosphorIcon(
              PhosphorIconsDuotone.user,
              color: fgColor,
              size: widget.size * 0.50,
            ),
    );
  }
}
