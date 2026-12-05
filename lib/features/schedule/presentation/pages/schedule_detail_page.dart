import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_design_system.dart';
import '../../../../shared/widgets/app_design_widgets.dart';
import '../../data/models/schedule_model.dart';
import '../../data/repositories/schedule_repository.dart';

class ScheduleDetailPage extends StatefulWidget {
  const ScheduleDetailPage({super.key});

  @override
  State<ScheduleDetailPage> createState() => _ScheduleDetailPageState();
}

class _ScheduleDetailPageState extends State<ScheduleDetailPage> {
  static const ScheduleRepository _repository = ScheduleRepository();

  ScheduleModel? _schedule;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadSchedule();
  }

  Future<void> _loadSchedule() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final schedule = await _repository.getMySchedule();
      if (!mounted) return;
      setState(() {
        _schedule = schedule;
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: AppMeshBackground(
        child: SafeArea(
          child: RefreshIndicator(
            color: AppColors.primary,
            onRefresh: _loadSchedule,
            child: _buildBody(),
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const CustomScrollView(
        physics: AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverFillRemaining(
            hasScrollBody: false,
            child: AppPageLoadingView(),
          ),
        ],
      );
    }

    if (_errorMessage != null) {
      return CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverFillRemaining(
            child: ErrorState(
              message: _errorMessage!,
              retryLabel: AppL10n.t(context, 'retry'),
              onRetry: _loadSchedule,
            ),
          ),
        ],
      );
    }

    final schedule = _schedule!;

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _PageHeader(
            title: AppL10n.t(context, 'today_shift'),
            subtitle: AppL10n.t(context, 'today_shift_sub'),
          ),
          const SizedBox(height: 20),
          _ShiftHeroCard(schedule: schedule),
          const SizedBox(height: 14),
          _InfoCard(
            title: AppL10n.t(context, 'work_location'),
            items: [
              _InfoItemData(
                icon: PhosphorIconsDuotone.mapPin,
                label: 'Location',
                value: schedule.workLocation,
              ),
              _InfoItemData(
                icon: PhosphorIconsDuotone.usersThree,
                label: 'Department',
                value: schedule.department,
              ),
              _InfoItemData(
                icon: PhosphorIconsDuotone.buildings,
                label: 'Company',
                value: schedule.company,
              ),
            ],
          ),
          const SizedBox(height: 14),
          _UpcomingScheduleCard(
            items: schedule.upcomingSchedules,
          ),
        ],
      ),
    );
  }
}

class _PageHeader extends StatelessWidget {
  final String title;
  final String subtitle;

  const _PageHeader({
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const AppGlassBackButton(),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTypography.titleLarge(),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: AppTypography.caption(),
              ),
            ],
          ),
        ),
        const IconChip(
          icon: PhosphorIconsDuotone.calendarDots,
          size: 42,
          iconSize: 21,
          borderRadius: 14,
        ),
      ],
    );
  }
}

class _ShiftHeroCard extends StatelessWidget {
  final ScheduleModel schedule;

  const _ShiftHeroCard({
    required this.schedule,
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            schedule.shiftName,
            style: AppTypography.titleLarge(color: Colors.white).copyWith(
              fontSize: 22,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const PhosphorIcon(
                PhosphorIconsDuotone.calendarBlank,
                size: 14,
                color: Colors.white70,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  schedule.dateLabel,
                  style: AppTypography.caption(
                    color: Colors.white.withValues(alpha: 0.85),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          GlassCard(
            variant: GlassCardVariant.emeraldHero,
            borderRadius: 18,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            child: Row(
              children: [
                _ShiftTimeItem(
                  label: 'Start',
                  value: schedule.startTime,
                  icon: PhosphorIconsDuotone.arrowDownLeft,
                ),
                Expanded(
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.20),
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const PhosphorIcon(
                              PhosphorIconsDuotone.timer,
                              size: 13,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              schedule.duration,
                              style: AppTypography.caption(color: Colors.white)
                                  .copyWith(fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const SizedBox(width: 10),
                          Container(
                            width: 7,
                            height: 7,
                            decoration: const BoxDecoration(
                              color: Color(0xFF6EE7B7),
                              shape: BoxShape.circle,
                            ),
                          ),
                          Expanded(
                            child: Container(
                              height: 2,
                              color: Colors.white38,
                            ),
                          ),
                          Container(
                            width: 7,
                            height: 7,
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 10),
                        ],
                      ),
                    ],
                  ),
                ),
                _ShiftTimeItem(
                  label: 'End',
                  value: schedule.endTime,
                  icon: PhosphorIconsDuotone.arrowUpRight,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ShiftTimeItem extends StatelessWidget {
  final String label;
  final String value;
  final PhosphorDuotoneIconData icon;

  const _ShiftTimeItem({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        PhosphorIcon(
          icon,
          color: Colors.white,
          size: 20,
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: AppTypography.tabular(
            size: 18,
            weight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          label,
          style: AppTypography.caption(
            color: Colors.white.withValues(alpha: 0.8),
          ).copyWith(fontSize: 11),
        ),
      ],
    );
  }
}

class _InfoItemData {
  final PhosphorDuotoneIconData icon;
  final String label;
  final String value;

  const _InfoItemData({
    required this.icon,
    required this.label,
    required this.value,
  });
}

class _InfoCard extends StatelessWidget {
  final String title;
  final List<_InfoItemData> items;

  const _InfoCard({
    required this.title,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            icon: PhosphorIconsDuotone.buildings,
            title: title,
          ),
          const SizedBox(height: 8),
          ...items.map(
            (item) => InfoRow(
              icon: item.icon,
              label: item.label,
              value: item.value,
            ),
          ),
        ],
      ),
    );
  }
}

class _UpcomingScheduleCard extends StatelessWidget {
  final List<ScheduleUpcomingModel> items;

  const _UpcomingScheduleCard({
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            icon: PhosphorIconsDuotone.calendarCheck,
            title: AppL10n.t(context, 'next_schedule'),
          ),
          const SizedBox(height: 14),
          if (items.isEmpty)
            const EmptyState(
              icon: PhosphorIconsDuotone.calendarBlank,
              title: 'No upcoming schedule found',
            )
          else
            ...items.map((item) {
              final lower = item.subtitle.toLowerCase();
              final isOff = lower.contains('off') || lower.contains('holiday');
              final isLeave =
                  lower.contains('leave') || lower.contains('permission');
              final icon = isOff
                  ? PhosphorIconsDuotone.moonStars
                  : isLeave
                      ? PhosphorIconsDuotone.calendarBlank
                      : PhosphorIconsDuotone.calendarCheck;
              final color = isOff
                  ? AppColors.statusOffDay
                  : isLeave
                      ? AppColors.statusLeave
                      : AppColors.primaryDark;
              final softColor = isOff
                  ? AppColors.statusOffDaySoft
                  : isLeave
                      ? AppColors.statusLeaveSoft
                      : AppColors.primaryLight;

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    IconChip(
                      icon: icon,
                      color: color,
                      backgroundColor: softColor,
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
                            item.title,
                            style: AppTypography.caption().copyWith(
                              fontSize: 11,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            item.subtitle,
                            style: AppTypography.bodyBold(),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}
