import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../../../../core/theme/app_design_system.dart';
import '../../../../shared/widgets/app_design_widgets.dart';
import '../../data/models/announcement_model.dart';
import '../../data/models/attendance_log_model.dart';
import '../../data/models/attendance_summary_model.dart';
import '../pages/announcement_detail_page.dart';

class HomeCurvedHeroSection extends StatefulWidget {
  final AttendanceSummaryModel summary;
  final VoidCallback onNotificationTap;
  final VoidCallback onShiftTap;
  final VoidCallback onClockTap;

  const HomeCurvedHeroSection({
    super.key,
    required this.summary,
    required this.onNotificationTap,
    required this.onShiftTap,
    required this.onClockTap,
  });

  @override
  State<HomeCurvedHeroSection> createState() => _HomeCurvedHeroSectionState();
}

class _HomeCurvedHeroSectionState extends State<HomeCurvedHeroSection> {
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

  String get _cleanGreeting {
    return widget.summary.greeting.trim().replaceAll(RegExp(r',+$'), '');
  }

  String get _firstName {
    final name = widget.summary.employeeName.trim();
    if (name.isEmpty) return 'Employee';
    return name.split(' ').first;
  }

  String get _initial {
    final name = widget.summary.employeeName.trim();
    if (name.isEmpty) return 'E';
    return name.substring(0, 1).toUpperCase();
  }

  bool get _hasAvatar {
    final avatar = widget.summary.avatarAsset;
    return avatar != null && avatar.trim().isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    final summary = widget.summary;
    final hasCheckedIn = summary.checkInTime != '--:--' &&
        summary.checkInTime.trim().isNotEmpty;
    final hasCheckedOut = summary.checkOutTime != '--:--' &&
        summary.checkOutTime.trim().isNotEmpty;

    final String ctaLabel;
    final PhosphorDuotoneIconData ctaIcon;
    if (hasCheckedOut) {
      ctaLabel = 'Attendance Completed';
      ctaIcon = PhosphorIconsDuotone.sealCheck;
    } else if (hasCheckedIn) {
      ctaLabel = 'Clock Out Now';
      ctaIcon = PhosphorIconsDuotone.signOut;
    } else {
      ctaLabel = 'Clock In Now';
      ctaIcon = PhosphorIconsDuotone.fingerprint;
    }

    return Stack(
      children: [
        // Decorative emerald backdrop sits cleanly behind vertical flow so cards never overlap text.
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: 236,
          child: IgnorePointer(
            child: Container(
              decoration: const BoxDecoration(
                gradient: AppColors.heroGradient,
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(34),
                ),
              ),
              child: Stack(
                children: [
                  Positioned(
                    top: -40,
                    right: -30,
                    child: Container(
                      width: 170,
                      height: 170,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.10),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 20,
                    left: -50,
                    child: Container(
                      width: 140,
                      height: 140,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.08),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _HeroAvatar(
                    avatarAsset: summary.avatarAsset,
                    avatarUrl: summary.avatarUrl,
                    employeeName: summary.employeeName,
                    initial: _initial,
                    hasAvatar: _hasAvatar,
                    isCheckedIn: hasCheckedIn && !hasCheckedOut,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$_cleanGreeting, $_firstName',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.titleLarge(color: Colors.white)
                              .copyWith(fontSize: 18),
                        ),
                        const SizedBox(height: 3),
                        Row(
                          children: [
                            const PhosphorIcon(
                              PhosphorIconsDuotone.calendarBlank,
                              size: 13,
                              color: Colors.white70,
                            ),
                            const SizedBox(width: 5),
                            Flexible(
                              child: Text(
                                summary.todayLabel,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.caption(
                                  color: Colors.white.withValues(alpha: 0.85),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  _HeroNotificationBell(
                    count: summary.notificationCount,
                    onTap: widget.onNotificationTap,
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _clockString,
                          style: AppTypography.display(color: Colors.white)
                              .copyWith(fontSize: 40),
                        ),
                        const SizedBox(height: 5),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const PhosphorIcon(
                              PhosphorIconsDuotone.mapPin,
                              size: 14,
                              color: Colors.white70,
                            ),
                            const SizedBox(width: 5),
                            Flexible(
                              child: Text(
                                summary.workLocation,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.caption(
                                  color: Colors.white.withValues(alpha: 0.86),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  GlassCard(
                    variant: GlassCardVariant.emeraldHero,
                    borderRadius: AppRadius.pill,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 6,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        PhosphorIcon(
                          hasCheckedOut
                              ? PhosphorIconsDuotone.sealCheck
                              : hasCheckedIn
                                  ? PhosphorIconsDuotone.checkCircle
                                  : PhosphorIconsDuotone.clock,
                          size: 14,
                          color: hasCheckedIn
                              ? const Color(0xFFA7F3D0)
                              : const Color(0xFFFDE68A),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          summary.attendanceStatus,
                          style: AppTypography.caption(color: Colors.white)
                              .copyWith(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              GlassCard(
                variant: GlassCardVariant.light,
                borderRadius: 24,
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: widget.onShiftTap,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surface.withValues(alpha: 0.86),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          children: [
                            const IconChip(
                              icon: PhosphorIconsDuotone.calendarDots,
                              size: 34,
                              iconSize: 18,
                              borderRadius: 11,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    summary.shiftName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.bodyBold()
                                        .copyWith(fontSize: 13),
                                  ),
                                  Text(
                                    summary.shiftTime,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.caption()
                                        .copyWith(fontSize: 11),
                                  ),
                                ],
                              ),
                            ),
                            const PhosphorIcon(
                              PhosphorIconsDuotone.caretRight,
                              color: AppColors.textSoft,
                              size: 18,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: _BridgeMetricItem(
                            icon: PhosphorIconsDuotone.arrowDownLeft,
                            iconColor: AppColors.statusPresent,
                            label: 'Check In',
                            value: summary.checkInTime,
                          ),
                        ),
                        Container(
                          width: 1,
                          height: 30,
                          color: AppColors.border,
                        ),
                        Expanded(
                          child: _BridgeMetricItem(
                            icon: PhosphorIconsDuotone.arrowUpRight,
                            iconColor: AppColors.statusLate,
                            label: 'Check Out',
                            value: summary.checkOutTime,
                          ),
                        ),
                        Container(
                          width: 1,
                          height: 30,
                          color: AppColors.border,
                        ),
                        Expanded(
                          child: _BridgeMetricItem(
                            icon: PhosphorIconsDuotone.timer,
                            iconColor: AppColors.statusLeave,
                            label: 'Total',
                            value: summary.totalHours,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    PrimaryButton(
                      label: ctaLabel,
                      icon: ctaIcon,
                      height: 48,
                      isSoftMuted: hasCheckedOut,
                      onPressed: widget.onClockTap,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _HeroAvatar extends StatelessWidget {
  final String? avatarAsset;
  final String? avatarUrl;
  final String employeeName;
  final String initial;
  final bool hasAvatar;
  final bool isCheckedIn;

  const _HeroAvatar({
    required this.avatarAsset,
    this.avatarUrl,
    required this.employeeName,
    required this.initial,
    required this.hasAvatar,
    required this.isCheckedIn,
  });

  @override
  Widget build(BuildContext context) {
    final hasNetworkAvatar =
        avatarUrl != null && avatarUrl!.trim().isNotEmpty;

    final Widget avatar;
    if (hasNetworkAvatar) {
      avatar = AppUserAvatar(
        avatarUrl: avatarUrl,
        name: employeeName,
        size: 46,
        borderRadius: 16,
        isOnDarkHero: true,
      );
    } else if (hasAvatar) {
      avatar = ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Image.asset(
          avatarAsset!,
          width: 46,
          height: 46,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _fallback(),
        ),
      );
    } else {
      avatar = _fallback();
    }

    return Stack(
      clipBehavior: Clip.none,
      children: [
        avatar,
        Positioned(
          right: -2,
          bottom: -2,
          child: Container(
            width: 13,
            height: 13,
            decoration: BoxDecoration(
              color: isCheckedIn
                  ? const Color(0xFF34D399)
                  : const Color(0xFFFBBF24),
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.primaryDark, width: 2),
            ),
          ),
        ),
      ],
    );
  }

  Widget _fallback() {
    return Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.20),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.36)),
      ),
      alignment: Alignment.center,
      child: Text(
        initial,
        style: AppTypography.titleLarge(color: Colors.white).copyWith(
          fontSize: 18,
        ),
      ),
    );
  }
}

class _HeroNotificationBell extends StatelessWidget {
  final int count;
  final VoidCallback onTap;

  const _HeroNotificationBell({
    required this.count,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        GlassCard(
          variant: GlassCardVariant.emeraldHero,
          borderRadius: 15,
          padding: EdgeInsets.zero,
          onTap: onTap,
          child: const SizedBox(
            width: 48,
            height: 48,
            child: Center(
              child: PhosphorIcon(
                PhosphorIconsDuotone.bellRinging,
                color: Colors.white,
                size: 22,
              ),
            ),
          ),
        ),
        if (count > 0)
          Positioned(
            top: -4,
            right: -4,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
              constraints: const BoxConstraints(minWidth: 18),
              decoration: BoxDecoration(
                color: AppColors.danger,
                borderRadius: BorderRadius.circular(AppRadius.pill),
                border: Border.all(color: AppColors.primaryDark, width: 1.5),
              ),
              child: Text(
                count > 99 ? '99+' : count.toString(),
                textAlign: TextAlign.center,
                style: AppTypography.caption(color: Colors.white).copyWith(
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _BridgeMetricItem extends StatelessWidget {
  final PhosphorDuotoneIconData icon;
  final Color iconColor;
  final String label;
  final String value;

  const _BridgeMetricItem({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            PhosphorIcon(icon, size: 13, color: iconColor),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.caption().copyWith(fontSize: 11),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            style: AppTypography.tabular(size: 15, weight: FontWeight.w800),
          ),
        ),
      ],
    );
  }
}

class HomeQuickActions extends StatelessWidget {
  final ValueChanged<int>? onOpenTab;
  final VoidCallback onScheduleTap;
  final VoidCallback onPayslipTap;

  const HomeQuickActions({
    super.key,
    this.onOpenTab,
    required this.onScheduleTap,
    required this.onPayslipTap,
  });

  @override
  Widget build(BuildContext context) {
    final actions = [
      const _QuickActionData(
        title: 'Schedule',
        icon: PhosphorIconsDuotone.calendarDots,
        color: AppColors.primaryDark,
        softColor: AppColors.primaryLight,
        actionType: _QuickActionType.schedule,
      ),
      const _QuickActionData(
        title: 'Request',
        icon: PhosphorIconsDuotone.paperPlaneTilt,
        color: AppColors.info,
        softColor: AppColors.infoSoft,
        tabIndex: 3,
      ),
      const _QuickActionData(
        title: 'History',
        icon: PhosphorIconsDuotone.clockCounterClockwise,
        color: AppColors.primary,
        softColor: AppColors.primaryLight,
        tabIndex: 1,
      ),
      const _QuickActionData(
        title: 'Payslip',
        icon: PhosphorIconsDuotone.wallet,
        color: AppColors.purple,
        softColor: AppColors.purpleSoft,
        actionType: _QuickActionType.payslip,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(
          icon: PhosphorIconsDuotone.gridFour,
          title: 'Quick Actions',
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
                      if (action.actionType == _QuickActionType.schedule) {
                        onScheduleTap();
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

enum _QuickActionType { tab, schedule, payslip }

class _QuickActionData {
  final String title;
  final PhosphorDuotoneIconData icon;
  final Color color;
  final Color softColor;
  final int? tabIndex;
  final _QuickActionType actionType;

  const _QuickActionData({
    required this.title,
    required this.icon,
    required this.color,
    required this.softColor,
    this.tabIndex,
    this.actionType = _QuickActionType.tab,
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
    return AppCard(
      borderRadius: 18,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconChip(
            icon: action.icon,
            color: action.color,
            backgroundColor: action.softColor,
            size: 40,
            iconSize: 21,
            borderRadius: 13,
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              action.title,
              maxLines: 1,
              textAlign: TextAlign.center,
              style: AppTypography.caption(color: AppColors.textDark).copyWith(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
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
    final totalDays = summary.presentCount +
        summary.lateCount +
        summary.leaveCount +
        summary.absentCount;
    final onTimeRatio =
        totalDays > 0 ? (summary.presentCount / totalDays).clamp(0.0, 1.0) : 0.0;
    final percentage = (onTimeRatio * 100).round();

    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const IconChip(
                icon: PhosphorIconsDuotone.chartBar,
                size: 34,
                iconSize: 18,
                borderRadius: 11,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Monthly Overview',
                      style: AppTypography.titleMedium(),
                    ),
                    Text(
                      totalDays > 0
                          ? '$totalDays recorded workdays this month'
                          : 'Monthly attendance summary',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.caption().copyWith(fontSize: 11),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                width: 56,
                height: 56,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CustomPaint(
                      size: const Size(56, 56),
                      painter: _AttendanceArcPainter(progress: onTimeRatio),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '$percentage%',
                          style: AppTypography.tabular(
                            size: 12,
                            weight: FontWeight.w800,
                            color: AppColors.primaryDark,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: StatTile(
                  icon: PhosphorIconsDuotone.checkCircle,
                  value: summary.presentCount.toString(),
                  label: 'Present',
                  color: AppColors.statusPresent,
                  softColor: AppColors.statusPresentSoft,
                  elevatedCard: false,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: StatTile(
                  icon: PhosphorIconsDuotone.clock,
                  value: summary.lateCount.toString(),
                  label: 'Late',
                  color: AppColors.statusLate,
                  softColor: AppColors.statusLateSoft,
                  elevatedCard: false,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: StatTile(
                  icon: PhosphorIconsDuotone.calendarBlank,
                  value: summary.leaveCount.toString(),
                  label: 'Leave',
                  color: AppColors.statusLeave,
                  softColor: AppColors.statusLeaveSoft,
                  elevatedCard: false,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: StatTile(
                  icon: PhosphorIconsDuotone.xCircle,
                  value: summary.absentCount.toString(),
                  label: 'Absent',
                  color: AppColors.statusAbsent,
                  softColor: AppColors.statusAbsentSoft,
                  elevatedCard: false,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(13),
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.14),
              ),
            ),
            child: Row(
              children: [
                const PhosphorIcon(
                  PhosphorIconsDuotone.calendarCheck,
                  color: AppColors.primaryDark,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${summary.remainingLeave} days remaining leave available',
                    style: AppTypography.caption(color: AppColors.primaryDark)
                        .copyWith(fontWeight: FontWeight.w700),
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

class _AttendanceArcPainter extends CustomPainter {
  final double progress;

  const _AttendanceArcPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - 6) / 2;
    const strokeWidth = 5.5;

    final trackPaint = Paint()
      ..color = AppColors.primaryLight
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    canvas.drawCircle(center, radius, trackPaint);

    if (progress <= 0) return;

    final sweepAngle = 2 * math.pi * progress.clamp(0.0, 1.0);
    final arcPaint = Paint()
      ..shader = const SweepGradient(
        startAngle: -math.pi / 2,
        endAngle: 1.5 * math.pi,
        colors: [
          AppColors.primaryBright,
          AppColors.primaryDark,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius))
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      sweepAngle,
      false,
      arcPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _AttendanceArcPainter oldDelegate) {
    return oldDelegate.progress != progress;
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
      return const EmptyState(
        icon: PhosphorIconsDuotone.megaphoneSimple,
        title: 'No announcements yet.',
        subtitle: 'HR updates and notices will appear here.',
      );
    }

    return Column(
      children: items.map((item) {
        final style = _announcementStyle(item.priority);

        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: AppCard(
            padding: const EdgeInsets.all(14),
            borderColor: item.priority.toLowerCase() == 'normal'
                ? AppColors.border
                : style.color.withValues(alpha: 0.28),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => AnnouncementDetailPage(
                    announcement: item,
                  ),
                ),
              );
            },
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IconChip(
                  icon: style.icon,
                  color: style.color,
                  backgroundColor: style.softColor,
                  size: 38,
                  iconSize: 19,
                  borderRadius: 12,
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
                              style: AppTypography.bodyBold(),
                            ),
                          ),
                          if (item.priority.toLowerCase() != 'normal') ...[
                            const SizedBox(width: 8),
                            StatusChip(
                              label: _priorityLabel(item.priority),
                              icon: style.icon,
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
                        style: AppTypography.caption().copyWith(
                          height: 1.45,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      if (item.createdAt != null) ...[
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const PhosphorIcon(
                              PhosphorIconsDuotone.calendarBlank,
                              size: 12,
                              color: AppColors.textMuted,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              _formatAnnouncementDate(item.createdAt!),
                              style: AppTypography.caption(
                                color: AppColors.textMuted,
                              ).copyWith(fontSize: 11),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 4),
                const PhosphorIcon(
                  PhosphorIconsDuotone.caretRight,
                  color: AppColors.textMuted,
                  size: 18,
                ),
              ],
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
  final PhosphorDuotoneIconData icon;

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
        icon: PhosphorIconsDuotone.warning,
      );
    case 'important':
      return const _AnnouncementStyle(
        color: AppColors.statusLate,
        softColor: AppColors.statusLateSoft,
        icon: PhosphorIconsDuotone.warningCircle,
      );
    default:
      return const _AnnouncementStyle(
        color: AppColors.primaryDark,
        softColor: AppColors.primaryLight,
        icon: PhosphorIconsDuotone.megaphoneSimple,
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
      padding: const EdgeInsets.only(bottom: 8),
      child: AppCard(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 56,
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
                      size: 18,
                      weight: FontWeight.w800,
                      color: statusColor,
                    ),
                  ),
                  Text(
                    item.day,
                    style: AppTypography.caption(color: statusColor)
                        .copyWith(fontSize: 11),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 12,
                    runSpacing: 6,
                    children: [
                      _MiniTime(
                        icon: PhosphorIconsDuotone.arrowDownLeft,
                        iconColor: AppColors.statusPresent,
                        label: 'In',
                        value: item.checkIn,
                      ),
                      _MiniTime(
                        icon: PhosphorIconsDuotone.arrowUpRight,
                        iconColor: AppColors.statusLate,
                        label: 'Out',
                        value: item.checkOut,
                      ),
                      _MiniTime(
                        icon: PhosphorIconsDuotone.timer,
                        iconColor: AppColors.statusLeave,
                        label: 'Total',
                        value: item.totalHours,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const PhosphorIcon(
                        PhosphorIconsDuotone.mapPin,
                        size: 13,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          item.location,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.caption().copyWith(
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
            StatusChip.forStatus(item.status),
          ],
        ),
      ),
    );
  }
}

class _MiniTime extends StatelessWidget {
  final PhosphorDuotoneIconData icon;
  final Color iconColor;
  final String label;
  final String value;

  const _MiniTime({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            PhosphorIcon(icon, size: 12, color: iconColor),
            const SizedBox(width: 3),
            Text(
              label,
              style: AppTypography.caption(color: AppColors.textMuted)
                  .copyWith(fontSize: 10),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: AppTypography.tabular(size: 13, weight: FontWeight.w800),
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
    return AppCard(
      padding: padding,
      child: child,
    );
  }
}

class HomeSectionHeader extends StatelessWidget {
  final PhosphorDuotoneIconData? icon;
  final String title;
  final String action;
  final VoidCallback? onActionTap;

  const HomeSectionHeader({
    super.key,
    this.icon,
    required this.title,
    required this.action,
    this.onActionTap,
  });

  @override
  Widget build(BuildContext context) {
    return SectionHeader(
      icon: icon,
      title: title,
      actionLabel: action,
      onActionTap: onActionTap,
    );
  }
}
