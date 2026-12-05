import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../shared/widgets/app_surface_card.dart';
import '../../data/models/announcement_model.dart';
import '../../data/models/attendance_log_model.dart';
import '../../data/models/attendance_summary_model.dart';
import '../pages/announcement_detail_page.dart';

class HomeHeader extends StatelessWidget {
  final AttendanceSummaryModel summary;
  final VoidCallback onNotificationTap;

  const HomeHeader({
    super.key,
    required this.summary,
    required this.onNotificationTap,
  });

  String get _firstName {
    final name = summary.employeeName.trim();
    if (name.isEmpty) {
      return 'Employee';
    }
    return name.split(' ').first;
  }

  String get _initial {
    final name = summary.employeeName.trim();
    if (name.isEmpty) {
      return 'E';
    }
    return name.substring(0, 1).toUpperCase();
  }

  bool get _hasAvatar {
    final avatar = summary.avatarAsset;
    return avatar != null && avatar.trim().isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _EmployeeAvatar(
          avatarAsset: summary.avatarAsset,
          initial: _initial,
          hasAvatar: _hasAvatar,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${summary.greeting}, $_firstName',
                style: const TextStyle(
                  fontSize: 18,
                  color: AppColors.textDark,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 3),
              Row(
                children: [
                  const Icon(
                    Icons.calendar_today_rounded,
                    size: 12,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 5),
                  Flexible(
                    child: Text(
                      summary.todayLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSoft,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Stack(
          clipBehavior: Clip.none,
          children: [
            Material(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(15),
              child: InkWell(
                borderRadius: BorderRadius.circular(15),
                onTap: onNotificationTap,
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: AppColors.border),
                    boxShadow: AppShadows.card,
                  ),
                  child: const Icon(
                    Icons.notifications_none_rounded,
                    color: AppColors.textDark,
                    size: 22,
                  ),
                ),
              ),
            ),
            if (summary.notificationCount > 0)
              Positioned(
                top: -4,
                right: -4,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                  constraints: const BoxConstraints(minWidth: 18),
                  decoration: BoxDecoration(
                    color: AppColors.danger,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    border: Border.all(color: Colors.white, width: 1.5),
                  ),
                  child: Text(
                    summary.notificationCount > 99
                        ? '99+'
                        : summary.notificationCount.toString(),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _EmployeeAvatar extends StatelessWidget {
  final String? avatarAsset;
  final String initial;
  final bool hasAvatar;

  const _EmployeeAvatar({
    required this.avatarAsset,
    required this.initial,
    required this.hasAvatar,
  });

  @override
  Widget build(BuildContext context) {
    if (!hasAvatar) {
      return _InitialAvatar(initial: initial);
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Image.asset(
        avatarAsset!,
        width: 46,
        height: 46,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return _InitialAvatar(initial: initial);
        },
      ),
    );
  }
}

class _InitialAvatar extends StatelessWidget {
  final String initial;

  const _InitialAvatar({
    required this.initial,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.2),
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        initial,
        style: const TextStyle(
          color: AppColors.primaryDark,
          fontSize: 18,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class HomeTodayAttendanceCard extends StatefulWidget {
  final AttendanceSummaryModel summary;
  final VoidCallback? onClockTap;

  const HomeTodayAttendanceCard({
    super.key,
    required this.summary,
    this.onClockTap,
  });

  @override
  State<HomeTodayAttendanceCard> createState() =>
      _HomeTodayAttendanceCardState();
}

class _HomeTodayAttendanceCardState extends State<HomeTodayAttendanceCard> {
  late DateTime _now;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _now = DateTime.now();
    _timer = Timer.periodic(const Duration(seconds: 15), (_) {
      if (!mounted) return;
      final current = DateTime.now();
      if (current.minute != _now.minute || current.hour != _now.hour) {
        setState(() => _now = current);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String get _clockString {
    final h = _now.hour.toString().padLeft(2, '0');
    final m = _now.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  @override
  Widget build(BuildContext context) {
    final summary = widget.summary;
    final hasCheckedIn = summary.checkInTime != '--:--' &&
        summary.checkInTime.trim().isNotEmpty;
    final hasCheckedOut = summary.checkOutTime != '--:--' &&
        summary.checkOutTime.trim().isNotEmpty;

    final String ctaLabel;
    final IconData ctaIcon;
    if (hasCheckedOut) {
      ctaLabel = 'Attendance Completed';
      ctaIcon = Icons.verified_rounded;
    } else if (hasCheckedIn) {
      ctaLabel = 'Clock Out';
      ctaIcon = Icons.logout_rounded;
    } else {
      ctaLabel = 'Clock In';
      ctaIcon = Icons.login_rounded;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.location_on_rounded,
                size: 15,
                color: Colors.white70,
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  summary.workLocation,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.22),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: hasCheckedIn
                            ? const Color(0xFF6EE7B7)
                            : const Color(0xFFFDE68A),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      summary.attendanceStatus,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _clockString,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 40,
                  height: 1.0,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -1.0,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(width: 8),
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  summary.shiftTime,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          if (widget.onClockTap != null) ...[
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.primaryDark,
                  minimumSize: const Size(double.infinity, 46),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: widget.onClockTap,
                icon: Icon(ctaIcon, size: 19),
                label: Text(
                  ctaLabel,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.15),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _AttendanceTimeItem(
                    label: 'Check In',
                    value: summary.checkInTime,
                    icon: Icons.login_rounded,
                  ),
                ),
                Container(
                  width: 1,
                  height: 30,
                  color: Colors.white.withValues(alpha: 0.18),
                ),
                Expanded(
                  child: _AttendanceTimeItem(
                    label: 'Check Out',
                    value: summary.checkOutTime,
                    icon: Icons.logout_rounded,
                  ),
                ),
                Container(
                  width: 1,
                  height: 30,
                  color: Colors.white.withValues(alpha: 0.18),
                ),
                Expanded(
                  child: _AttendanceTimeItem(
                    label: 'Total',
                    value: summary.totalHours,
                    icon: Icons.timer_rounded,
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

class _AttendanceTimeItem extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _AttendanceTimeItem({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white70, size: 13),
            const SizedBox(width: 4),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w800,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

class HomeTodayShiftCard extends StatelessWidget {
  final AttendanceSummaryModel summary;
  final VoidCallback onTap;

  const HomeTodayShiftCard({
    super.key,
    required this.summary,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.card),
        onTap: onTap,
        child: HomeWhiteCard(
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.work_history_rounded,
                  color: AppColors.primaryDark,
                  size: 21,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Today Shift',
                      style: TextStyle(
                        color: AppColors.textSoft,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      summary.shiftName,
                      style: const TextStyle(
                        color: AppColors.textDark,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${summary.shiftTime} • ${summary.shiftLocation}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textSoft,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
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
      ),
    );
  }
}

class HomeQuickActions extends StatelessWidget {
  final ValueChanged<int>? onOpenTab;
  final VoidCallback onPayslipTap;

  const HomeQuickActions({
    super.key,
    this.onOpenTab,
    required this.onPayslipTap,
  });

  @override
  Widget build(BuildContext context) {
    final actions = [
      const _QuickActionData(
        title: 'Clock',
        icon: Icons.fingerprint_rounded,
        color: AppColors.primary,
        tabIndex: 2,
      ),
      const _QuickActionData(
        title: 'Request',
        icon: Icons.assignment_rounded,
        color: AppColors.statusLeave,
        tabIndex: 3,
      ),
      const _QuickActionData(
        title: 'Attendance',
        icon: Icons.fact_check_rounded,
        color: AppColors.statusPresent,
        tabIndex: 1,
      ),
      const _QuickActionData(
        title: 'Payslip',
        icon: Icons.payments_rounded,
        color: AppColors.statusLate,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const HomeSectionHeader(
          title: 'Quick Actions',
          action: '',
        ),
        const SizedBox(height: 10),
        Row(
          children: List.generate(
            actions.length,
            (index) {
              final action = actions[index];
              final isLast = index == actions.length - 1;

              return [
                Expanded(
                  child: _QuickActionButton(
                    action: action,
                    onTap: () {
                      if (action.tabIndex != null) {
                        onOpenTab?.call(action.tabIndex!);
                        return;
                      }
                      onPayslipTap();
                    },
                  ),
                ),
                if (!isLast) const SizedBox(width: 10),
              ];
            },
          ).expand((widget) => widget).toList(),
        ),
      ],
    );
  }
}

class _QuickActionData {
  final String title;
  final IconData icon;
  final Color color;
  final int? tabIndex;

  const _QuickActionData({
    required this.title,
    required this.icon,
    required this.color,
    this.tabIndex,
  });
}

class _QuickActionButton extends StatelessWidget {
  final _QuickActionData action;
  final VoidCallback onTap;

  const _QuickActionButton({
    required this.action,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          height: 88,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.border),
            boxShadow: AppShadows.card,
          ),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: action.color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    action.icon,
                    color: action.color,
                    size: 20,
                  ),
                ),
                const SizedBox(height: 8),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    action.title,
                    maxLines: 1,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.textDark,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class HomeMonthlyOverviewCard extends StatelessWidget {
  final AttendanceSummaryModel summary;

  const HomeMonthlyOverviewCard({
    super.key,
    required this.summary,
  });

  @override
  Widget build(BuildContext context) {
    return HomeWhiteCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Monthly Overview',
            style: TextStyle(
              color: AppColors.textDark,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _OverviewItem(
                  value: summary.presentCount.toString(),
                  label: 'Present',
                  color: AppColors.statusPresent,
                  softColor: AppColors.statusPresentSoft,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _OverviewItem(
                  value: summary.lateCount.toString(),
                  label: 'Late',
                  color: AppColors.statusLate,
                  softColor: AppColors.statusLateSoft,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _OverviewItem(
                  value: summary.leaveCount.toString(),
                  label: 'Leave',
                  color: AppColors.statusLeave,
                  softColor: AppColors.statusLeaveSoft,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _OverviewItem(
                  value: summary.absentCount.toString(),
                  label: 'Absent',
                  color: AppColors.statusAbsent,
                  softColor: AppColors.statusAbsentSoft,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.beach_access_rounded,
                  color: AppColors.primaryDark,
                  size: 18,
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    '${summary.remainingLeave} days remaining leave available',
                    style: const TextStyle(
                      color: AppColors.primaryDark,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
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

class _OverviewItem extends StatelessWidget {
  final String value;
  final String label;
  final Color color;
  final Color softColor;

  const _OverviewItem({
    required this.value,
    required this.label,
    required this.color,
    required this.softColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
      decoration: BoxDecoration(
        color: AppColors.surfaceAlt,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: softColor,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              value,
              style: TextStyle(
                color: color,
                fontSize: 14,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textSoft,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class HomeAnnouncementList extends StatelessWidget {
  final List<AnnouncementModel> items;

  const HomeAnnouncementList({
    super.key,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const HomeWhiteCard(
        child: Center(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Column(
              children: [
                Icon(
                  Icons.campaign_outlined,
                  color: AppColors.textMuted,
                  size: 32,
                ),
                SizedBox(height: 8),
                Text(
                  'No announcements yet.',
                  style: TextStyle(
                    color: AppColors.textSoft,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Column(
      children: items.map((item) {
        final style = _announcementStyle(item.priority);

        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.card),
            child: InkWell(
              borderRadius: BorderRadius.circular(AppRadius.card),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => AnnouncementDetailPage(
                      announcement: item,
                    ),
                  ),
                );
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.card),
                  border: Border.all(
                    color: item.priority.toLowerCase() == 'normal'
                        ? AppColors.border
                        : style.color.withValues(alpha: 0.28),
                  ),
                  boxShadow: AppShadows.card,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: style.softColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        style.icon,
                        color: style.color,
                        size: 19,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  item.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: AppColors.textDark,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              if (item.priority.toLowerCase() != 'normal') ...[
                                const SizedBox(width: 8),
                                AppStatusBadge(
                                  label: _priorityLabel(item.priority),
                                  color: style.color,
                                  backgroundColor: style.softColor,
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            item.message,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.textSoft,
                              fontSize: 12,
                              height: 1.45,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          if (item.createdAt != null) ...[
                            const SizedBox(height: 6),
                            Text(
                              _formatAnnouncementDate(item.createdAt!),
                              style: const TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.textMuted,
                      size: 20,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _AnnouncementStyle {
  final Color color;
  final Color softColor;
  final IconData icon;

  const _AnnouncementStyle({
    required this.color,
    required this.softColor,
    required this.icon,
  });
}

_AnnouncementStyle _announcementStyle(String priority) {
  switch (priority.toLowerCase()) {
    case 'urgent':
      return const _AnnouncementStyle(
        color: AppColors.statusRejected,
        softColor: AppColors.statusRejectedSoft,
        icon: Icons.warning_amber_rounded,
      );
    case 'important':
      return const _AnnouncementStyle(
        color: AppColors.statusLate,
        softColor: AppColors.statusLateSoft,
        icon: Icons.priority_high_rounded,
      );
    default:
      return const _AnnouncementStyle(
        color: AppColors.primaryDark,
        softColor: AppColors.primaryLight,
        icon: Icons.campaign_rounded,
      );
  }
}

String _priorityLabel(String priority) {
  switch (priority.toLowerCase()) {
    case 'urgent':
      return 'URGENT';
    case 'important':
      return 'IMPORTANT';
    default:
      return 'NORMAL';
  }
}

String _formatAnnouncementDate(DateTime date) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  final localDate = date.toLocal();
  return '${localDate.day} ${months[localDate.month - 1]} ${localDate.year}';
}

class HomeRecentAttendanceCard extends StatelessWidget {
  final AttendanceLogModel item;

  const HomeRecentAttendanceCard({
    super.key,
    required this.item,
  });

  @override
  Widget build(BuildContext context) {
    final statusColor = AppColors.statusColor(item.status);
    final statusSoftColor = AppColors.statusSoftColor(item.status);

    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: HomeWhiteCard(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 56,
              decoration: BoxDecoration(
                color: statusSoftColor,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    item.date,
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    item.day,
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _MiniTime(label: 'In', value: item.checkIn),
                      const SizedBox(width: 16),
                      _MiniTime(label: 'Out', value: item.checkOut),
                      const SizedBox(width: 16),
                      _MiniTime(label: 'Total', value: item.totalHours),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_rounded,
                        size: 13,
                        color: AppColors.textMuted,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          item.location,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.textSoft,
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            AppStatusBadge(
              label: item.status,
              color: statusColor,
              backgroundColor: statusSoftColor,
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniTime extends StatelessWidget {
  final String label;
  final String value;

  const _MiniTime({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textMuted,
            fontSize: 10,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 1),
        Text(
          value,
          style: const TextStyle(
            color: AppColors.textDark,
            fontSize: 13,
            fontWeight: FontWeight.w700,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

class HomeWhiteCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const HomeWhiteCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });

  @override
  Widget build(BuildContext context) {
    return AppSurfaceCard(
      padding: padding,
      child: child,
    );
  }
}

class HomeSectionHeader extends StatelessWidget {
  final String title;
  final String action;
  final VoidCallback? onActionTap;

  const HomeSectionHeader({
    super.key,
    required this.title,
    required this.action,
    this.onActionTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: AppColors.textDark,
              letterSpacing: -0.2,
            ),
          ),
        ),
        if (action.isNotEmpty)
          InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: onActionTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              child: Text(
                action,
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
