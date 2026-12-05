import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_design_system.dart';
import 'app_design_widgets.dart';

/// Floating Liquid Glass navigation dock with consistent center Clock icon on every tab.
class AppBottomNav extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onItemSelected;

  const AppBottomNav({
    super.key,
    required this.selectedIndex,
    required this.onItemSelected,
  });

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        14,
        0,
        14,
        12 + (bottomPadding > 0 ? bottomPadding * 0.5 : 0),
      ),
      child: GlassCard(
        variant: GlassCardVariant.navPill,
        borderRadius: AppRadius.pill,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: SizedBox(
          height: 58,
          child: Row(
            children: [
              Expanded(
                child: _navItem(
                  index: 0,
                  icon: PhosphorIconsDuotone.house,
                  label: AppL10n.t(context, 'nav_home'),
                ),
              ),
              Expanded(
                child: _navItem(
                  index: 1,
                  icon: PhosphorIconsDuotone.calendarCheck,
                  label: AppL10n.t(context, 'nav_attendance'),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: _clockButton(),
              ),
              Expanded(
                child: _navItem(
                  index: 3,
                  icon: PhosphorIconsDuotone.paperPlaneTilt,
                  label: AppL10n.t(context, 'nav_request'),
                ),
              ),
              Expanded(
                child: _navItem(
                  index: 4,
                  icon: PhosphorIconsDuotone.userCircle,
                  label: AppL10n.t(context, 'nav_profile'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navItem({
    required int index,
    required PhosphorDuotoneIconData icon,
    required String label,
  }) {
    final bool isActive = selectedIndex == index;

    return InkWell(
      borderRadius: BorderRadius.circular(AppRadius.pill),
      onTap: () => onItemSelected(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        constraints: const BoxConstraints(minHeight: 48),
        margin: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        decoration: BoxDecoration(
          color: isActive ? AppColors.primaryLight : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          border: isActive
              ? Border.all(color: AppColors.primary.withValues(alpha: 0.20))
              : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            PhosphorIcon(
              icon,
              color: isActive ? AppColors.primaryDark : AppColors.textSoft,
              size: 21,
              duotoneSecondaryOpacity: isActive ? 0.38 : 0.16,
            ),
            const SizedBox(height: 2),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  style: AppTypography.caption(
                    color:
                        isActive ? AppColors.primaryDark : AppColors.textSoft,
                  ).copyWith(
                    fontSize: 10,
                    fontWeight: isActive ? FontWeight.w800 : FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _clockButton() {
    final bool isActive = selectedIndex == 2;

    return Tooltip(
      message: 'Clock',
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: () => onItemSelected(2),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isActive
                    ? const [AppColors.primaryBright, AppColors.primary]
                    : const [Color(0xFF10B981), AppColors.primaryDark],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withValues(alpha: isActive ? 0.92 : 0.55),
                width: isActive ? 2.2 : 1.4,
              ),
              boxShadow: AppShadows.emeraldGlow,
            ),
            child: const Center(
              child: PhosphorIcon(
                PhosphorIconsDuotone.fingerprint,
                color: Colors.white,
                size: 25,
                duotoneSecondaryOpacity: 0.35,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
