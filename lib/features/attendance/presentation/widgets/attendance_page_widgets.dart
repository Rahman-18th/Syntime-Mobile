import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../../../../core/theme/app_design_system.dart';
import '../../../../shared/widgets/app_design_widgets.dart';
import '../../data/models/attendance_record_model.dart';

class AttendancePageTitle extends StatelessWidget {
  const AttendancePageTitle({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const IconChip(
          icon: PhosphorIconsDuotone.calendarCheck,
          size: 44,
          iconSize: 22,
          borderRadius: 15,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Attendance Log',
                style: AppTypography.titleLarge(),
              ),
              const SizedBox(height: 2),
              Text(
                'Track daily check-in, hours, and monthly summary',
                style: AppTypography.caption(),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class AttendanceMonthSelector extends StatelessWidget {
  final String month;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  const AttendanceMonthSelector({
    super.key,
    required this.month,
    required this.onPrevious,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      variant: GlassCardVariant.light,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      borderRadius: 20,
      child: Row(
        children: [
          _CircleIconButton(
            icon: PhosphorIconsDuotone.caretLeft,
            onTap: onPrevious,
          ),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const PhosphorIcon(
                  PhosphorIconsDuotone.calendarDots,
                  size: 18,
                  color: AppColors.primaryDark,
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    month,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: AppTypography.titleMedium().copyWith(fontSize: 15),
                  ),
                ),
              ],
            ),
          ),
          _CircleIconButton(
            icon: PhosphorIconsDuotone.caretRight,
            onTap: onNext,
          ),
        ],
      ),
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  final PhosphorDuotoneIconData icon;
  final VoidCallback onTap;

  const _CircleIconButton({
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.primaryLight,
            shape: BoxShape.circle,
            border: Border.all(
              color: AppColors.primary.withValues(alpha: 0.16),
            ),
          ),
          alignment: Alignment.center,
          child: PhosphorIcon(
            icon,
            color: AppColors.primaryDark,
            size: 18,
          ),
        ),
      ),
    );
  }
}

class AttendanceSummaryGrid extends StatelessWidget {
  final int presentCount;
  final int lateCount;
  final int absentCount;
  final int leaveCount;

  const AttendanceSummaryGrid({
    super.key,
    required this.presentCount,
    required this.lateCount,
    required this.absentCount,
    required this.leaveCount,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: StatTile(
            value: presentCount.toString(),
            label: 'Present',
            icon: PhosphorIconsDuotone.checkCircle,
            color: AppColors.statusPresent,
            softColor: AppColors.statusPresentSoft,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: StatTile(
            value: lateCount.toString(),
            label: 'Late',
            icon: PhosphorIconsDuotone.clock,
            color: AppColors.statusLate,
            softColor: AppColors.statusLateSoft,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: StatTile(
            value: leaveCount.toString(),
            label: 'Leave',
            icon: PhosphorIconsDuotone.calendarBlank,
            color: AppColors.statusLeave,
            softColor: AppColors.statusLeaveSoft,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: StatTile(
            value: absentCount.toString(),
            label: 'Absent',
            icon: PhosphorIconsDuotone.xCircle,
            color: AppColors.statusAbsent,
            softColor: AppColors.statusAbsentSoft,
          ),
        ),
      ],
    );
  }
}

class AttendanceFilterChips extends StatelessWidget {
  final List<String> filters;
  final String selectedFilter;
  final ValueChanged<String> onChanged;

  const AttendanceFilterChips({
    super.key,
    required this.filters,
    required this.selectedFilter,
    required this.onChanged,
  });

  PhosphorDuotoneIconData _iconForFilter(String filter) {
    switch (filter) {
      case 'This Month':
        return PhosphorIconsDuotone.calendarCheck;
      case 'Last Month':
        return PhosphorIconsDuotone.clockCounterClockwise;
      case 'All':
        return PhosphorIconsDuotone.infinity;
      default:
        return PhosphorIconsDuotone.slidersHorizontal;
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: filters.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final filter = filters[index];
          final isActive = selectedFilter == filter;

          return InkWell(
            borderRadius: BorderRadius.circular(AppRadius.pill),
            onTap: () => onChanged(filter),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              padding: const EdgeInsets.symmetric(horizontal: 15),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                gradient: isActive ? AppColors.brandGradient : null,
                color: isActive ? null : AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.pill),
                border: Border.all(
                  color: isActive ? AppColors.primary : AppColors.border,
                ),
                boxShadow: isActive ? AppShadows.emeraldGlow : AppShadows.card,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  PhosphorIcon(
                    _iconForFilter(filter),
                    size: 15,
                    color: isActive ? Colors.white : AppColors.textSoft,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    filter,
                    style: AppTypography.caption(
                      color: isActive ? Colors.white : AppColors.textSoft,
                    ).copyWith(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class AttendanceRecordCard extends StatelessWidget {
  final AttendanceRecordModel item;

  const AttendanceRecordCard({
    super.key,
    required this.item,
  });

  @override
  Widget build(BuildContext context) {
    final statusColor = AppColors.statusColor(item.status);
    final statusSoftColor = AppColors.statusSoftColor(item.status);

    return AppCard(
      padding: const EdgeInsets.all(14),
      borderRadius: 18,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 52,
            height: 62,
            decoration: BoxDecoration(
              color: statusSoftColor,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: statusColor.withValues(alpha: 0.16)),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  item.date,
                  style: AppTypography.tabular(
                    size: 19,
                    weight: FontWeight.w800,
                    color: statusColor,
                  ),
                ),
                Text(
                  item.day,
                  style: AppTypography.caption(color: statusColor)
                      .copyWith(fontSize: 11, fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Wrap(
                        spacing: 14,
                        runSpacing: 6,
                        children: [
                          _TimeColumn(
                            icon: PhosphorIconsDuotone.arrowDownLeft,
                            iconColor: AppColors.statusPresent,
                            label: 'In',
                            value: item.checkIn,
                          ),
                          _TimeColumn(
                            icon: PhosphorIconsDuotone.arrowUpRight,
                            iconColor: AppColors.statusLate,
                            label: 'Out',
                            value: item.checkOut,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    StatusChip.forStatus(item.status),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const PhosphorIcon(
                      PhosphorIconsDuotone.timer,
                      size: 14,
                      color: AppColors.statusLeave,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      item.totalHours,
                      style: AppTypography.tabular(
                        size: 12,
                        weight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const PhosphorIcon(
                      PhosphorIconsDuotone.mapPin,
                      size: 14,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        item.location,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.caption().copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
                if (item.note.trim().isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceAlt,
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Row(
                      children: [
                        PhosphorIcon(
                          item.lateMinutes > 0
                              ? PhosphorIconsDuotone.warningCircle
                              : PhosphorIconsDuotone.note,
                          size: 14,
                          color: item.lateMinutes > 0
                              ? AppColors.statusLate
                              : AppColors.textSoft,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            item.note,
                            style: AppTypography.caption().copyWith(
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TimeColumn extends StatelessWidget {
  final PhosphorDuotoneIconData icon;
  final Color iconColor;
  final String label;
  final String value;

  const _TimeColumn({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            PhosphorIcon(icon, size: 12, color: iconColor),
            const SizedBox(width: 3),
            Text(
              label,
              style: AppTypography.caption().copyWith(fontSize: 10),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: AppTypography.tabular(size: 14, weight: FontWeight.w800),
        ),
      ],
    );
  }
}

class AttendanceEmptyView extends StatelessWidget {
  const AttendanceEmptyView({super.key});

  @override
  Widget build(BuildContext context) {
    return const EmptyState(
      icon: PhosphorIconsDuotone.calendarCheck,
      title: 'No attendance records yet.',
      subtitle: 'Try selecting another month or checking all records.',
    );
  }
}
