import 'package:flutter/material.dart';

import '../../../../app/app_routes.dart';
import '../../../../core/constants/app_colors.dart';
import '../../data/models/announcement_model.dart';
import '../../data/models/attendance_log_model.dart';
import '../../data/models/attendance_summary_model.dart';
import '../../data/repositories/home_repository.dart';
import 'announcement_detail_page.dart';

class HomePage extends StatefulWidget {
  final ValueChanged<int>? onOpenTab;

  const HomePage({
    super.key,
    this.onOpenTab,
  });

  @override
  State<HomePage> createState() =>
      _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final HomeRepository _repository =
  const HomeRepository();

  AttendanceSummaryModel? _summary;

  List<AttendanceLogModel> _attendanceLogs =
  [];

  List<AnnouncementModel> _announcements =
  [];

  bool _isLoading = true;

  String? _errorMessage;

  @override
  void initState() {
    super.initState();

    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final results = await Future.wait([
        _repository.getTodaySummary(),
        _repository.getAttendanceLogs(),
        _repository.getAnnouncements(),
      ]);

      final summary =
      results[0]
      as AttendanceSummaryModel;

      final attendanceLogs =
      results[1]
      as List<AttendanceLogModel>;

      final announcements =
      results[2]
      as List<AnnouncementModel>;

      if (!mounted) return;

      setState(() {
        _summary = summary;

        _attendanceLogs =
            attendanceLogs;

        _announcements =
            announcements;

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

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child:
        CircularProgressIndicator(),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding:
          const EdgeInsets.all(
            24,
          ),
          child: Column(
            mainAxisSize:
            MainAxisSize.min,
            children: [
              const Icon(
                Icons
                    .error_outline_rounded,
                size: 48,
                color:
                AppColors.danger,
              ),

              const SizedBox(
                height: 12,
              ),

              Text(
                _errorMessage!,
                textAlign:
                TextAlign.center,
                style:
                const TextStyle(
                  color:
                  AppColors.textDark,
                  fontWeight:
                  FontWeight.w700,
                ),
              ),

              const SizedBox(
                height: 16,
              ),

              FilledButton(
                onPressed:
                _loadDashboard,
                child:
                const Text(
                  'Retry',
                ),
              ),
            ],
          ),
        ),
      );
    }

    final summary = _summary!;

    return RefreshIndicator(
      onRefresh: _loadDashboard,
      child:
      SingleChildScrollView(
        physics:
        const AlwaysScrollableScrollPhysics(),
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
            _Header(
              summary: summary,
              onNotificationTap:
                  () async {
                await Navigator.of(
                  context,
                ).pushNamed(
                  AppRoutes
                      .notifications,
                );

                if (!mounted) {
                  return;
                }

                await _loadDashboard();
              },
            ),

            const SizedBox(
              height: 22,
            ),

            _TodayAttendanceCard(
              summary: summary,
            ),

            const SizedBox(
              height: 16,
            ),

            _TodayShiftCard(
              summary: summary,
              onTap: () {
                Navigator.of(
                  context,
                ).pushNamed(
                  AppRoutes
                      .scheduleDetail,
                );
              },
            ),

            const SizedBox(
              height: 12,
            ),

            _QuickActions(
              onOpenTab:
              widget.onOpenTab,
              onPayslipTap:
                  () async {
                await Navigator.of(
                  context,
                ).pushNamed(
                  AppRoutes.payslip,
                );

                if (!mounted) {
                  return;
                }

                await _loadDashboard();
              },
            ),

            const SizedBox(
              height: 18,
            ),

            _MonthlyOverviewCard(
              summary: summary,
            ),

            const SizedBox(
              height: 18,
            ),

            _SectionHeader(
              title:
              'HR Announcement',
              action:
              _announcements
                  .isEmpty
                  ? ''
                  : '${_announcements.length} announcements',
            ),

            const SizedBox(
              height: 12,
            ),

            _AnnouncementList(
              items:
              _announcements,
            ),

            const SizedBox(
              height: 18,
            ),

            _SectionHeader(
              title:
              'Recent Attendance',
              action: 'See all',
              onActionTap: () {
                widget.onOpenTab
                    ?.call(1);
              },
            ),

            const SizedBox(
              height: 12,
            ),

            if (_attendanceLogs
                .isEmpty)
              const _WhiteCard(
                child: Center(
                  child: Text(
                    'No attendance history yet.',
                    style:
                    TextStyle(
                      color:
                      AppColors
                          .textSoft,
                      fontWeight:
                      FontWeight
                          .w700,
                    ),
                  ),
                ),
              )
            else
              ..._attendanceLogs.map(
                    (item) => Padding(
                  padding:
                  const EdgeInsets
                      .only(
                    bottom: 4,
                  ),
                  child:
                  _RecentAttendanceCard(
                    item: item,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final AttendanceSummaryModel summary;

  final VoidCallback
  onNotificationTap;

  const _Header({
    required this.summary,
    required this.onNotificationTap,
  });

  String get _firstName {
    final name =
    summary.employeeName.trim();

    if (name.isEmpty) {
      return 'Employee';
    }

    return name
        .split(' ')
        .first;
  }

  String get _initial {
    final name =
    summary.employeeName.trim();

    if (name.isEmpty) {
      return 'E';
    }

    return name
        .substring(0, 1)
        .toUpperCase();
  }

  bool get _hasAvatar {
    final avatar =
        summary.avatarAsset;

    return avatar != null &&
        avatar.trim().isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _EmployeeAvatar(
          avatarAsset:
          summary.avatarAsset,
          initial: _initial,
          hasAvatar: _hasAvatar,
        ),

        const SizedBox(
          width: 12,
        ),

        Expanded(
          child: Column(
            crossAxisAlignment:
            CrossAxisAlignment.start,
            children: [
              Text(
                '${summary.greeting} $_firstName',
                style:
                const TextStyle(
                  fontSize: 18,
                  color:
                  AppColors.textDark,
                  fontWeight:
                  FontWeight.w900,
                  letterSpacing:
                  -0.2,
                ),
              ),

              const SizedBox(
                height: 5,
              ),

              Text(
                summary.todayLabel,
                style:
                const TextStyle(
                  fontSize: 12,
                  color:
                  AppColors.textSoft,
                  fontWeight:
                  FontWeight.w700,
                ),
              ),
            ],
          ),
        ),

        Stack(
          clipBehavior: Clip.none,
          children: [
            Material(
              color:
              AppColors.surface,
              borderRadius:
              BorderRadius.circular(
                22,
              ),
              child: InkWell(
                borderRadius:
                BorderRadius
                    .circular(
                  22,
                ),
                onTap:
                onNotificationTap,
                child: Container(
                  width: 46,
                  height: 46,
                  decoration:
                  BoxDecoration(
                    borderRadius:
                    BorderRadius
                        .circular(
                      22,
                    ),
                    border:
                    Border.all(
                      color:
                      AppColors
                          .border,
                    ),
                  ),
                  child:
                  const Icon(
                    Icons
                        .notifications_none_rounded,
                    color:
                    AppColors
                        .textDark,
                  ),
                ),
              ),
            ),

            if (summary
                .notificationCount >
                0)
              Positioned(
                top: -3,
                right: -3,
                child: Container(
                  padding:
                  const EdgeInsets
                      .all(
                    5,
                  ),
                  decoration:
                  const BoxDecoration(
                    color:
                    AppColors
                        .statusRejected,
                    shape:
                    BoxShape.circle,
                  ),
                  child: Text(
                    summary
                        .notificationCount
                        .toString(),
                    style:
                    const TextStyle(
                      color:
                      Colors.white,
                      fontSize: 9,
                      fontWeight:
                      FontWeight
                          .w900,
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

class _EmployeeAvatar
    extends StatelessWidget {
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
      return _InitialAvatar(
        initial: initial,
      );
    }

    return ClipRRect(
      borderRadius:
      BorderRadius.circular(18),
      child: Image.asset(
        avatarAsset!,
        width: 50,
        height: 50,
        fit: BoxFit.cover,
        errorBuilder: (
            context,
            error,
            stackTrace,
            ) {
          return _InitialAvatar(
            initial: initial,
          );
        },
      ),
    );
  }
}

class _InitialAvatar
    extends StatelessWidget {
  final String initial;

  const _InitialAvatar({
    required this.initial,
  });

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: 25,
      backgroundColor:
      AppColors.primaryLight,
      child: Text(
        initial,
        style:
        const TextStyle(
          color:
          AppColors.primaryDark,
          fontSize: 20,
          fontWeight:
          FontWeight.w900,
        ),
      ),
    );
  }
}

class _TodayAttendanceCard
    extends StatelessWidget {
  final AttendanceSummaryModel summary;

  const _TodayAttendanceCard({
    required this.summary,
  });

  @override
  Widget build(BuildContext context) {
    final statusColor =
    AppColors.statusColor(
      summary.attendanceStatus,
    );

    final statusSoftColor =
    AppColors.statusSoftColor(
      summary.attendanceStatus,
    );

    return Container(
      width: double.infinity,
      padding:
      const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color:
        AppColors.primaryDark,
        borderRadius:
        BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color:
            AppColors.primaryDark
                .withValues(
              alpha: 0.18,
            ),
            blurRadius: 24,
            offset:
            const Offset(
              0,
              14,
            ),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Today Attendance',
                  style:
                  TextStyle(
                    color:
                    Colors.white,
                    fontSize: 17,
                    fontWeight:
                    FontWeight
                        .w900,
                  ),
                ),
              ),

              Container(
                padding:
                const EdgeInsets
                    .symmetric(
                  horizontal: 11,
                  vertical: 7,
                ),
                decoration:
                BoxDecoration(
                  color:
                  statusSoftColor,
                  borderRadius:
                  BorderRadius
                      .circular(
                    999,
                  ),
                ),
                child: Text(
                  summary
                      .attendanceStatus,
                  style:
                  TextStyle(
                    color:
                    statusColor,
                    fontSize: 11,
                    fontWeight:
                    FontWeight
                        .w900,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(
            height: 6,
          ),

          Row(
            children: [
              const Icon(
                Icons
                    .location_on_rounded,
                size: 15,
                color:
                Colors.white70,
              ),

              const SizedBox(
                width: 5,
              ),

              Expanded(
                child: Text(
                  summary
                      .workLocation,
                  style:
                  const TextStyle(
                    color:
                    Colors.white70,
                    fontSize: 12,
                    fontWeight:
                    FontWeight
                        .w600,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(
            height: 22,
          ),

          Row(
            children: [
              Expanded(
                child:
                _AttendanceTimeItem(
                  label:
                  'Check In',
                  value:
                  summary
                      .checkInTime,
                  icon:
                  Icons
                      .login_rounded,
                ),
              ),

              Expanded(
                child:
                _AttendanceTimeItem(
                  label:
                  'Check Out',
                  value:
                  summary
                      .checkOutTime,
                  icon:
                  Icons
                      .logout_rounded,
                ),
              ),

              Expanded(
                child:
                _AttendanceTimeItem(
                  label: 'Total',
                  value:
                  summary
                      .totalHours,
                  icon:
                  Icons
                      .timer_rounded,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AttendanceTimeItem
    extends StatelessWidget {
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
        Icon(
          icon,
          color: Colors.white,
          size: 20,
        ),

        const SizedBox(
          height: 8,
        ),

        Text(
          value,
          style:
          const TextStyle(
            color:
            Colors.white,
            fontSize: 17,
            fontWeight:
            FontWeight.w900,
          ),
        ),

        const SizedBox(
          height: 4,
        ),

        Text(
          label,
          style:
          const TextStyle(
            color:
            Colors.white70,
            fontSize: 11,
            fontWeight:
            FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _TodayShiftCard
    extends StatelessWidget {
  final AttendanceSummaryModel summary;
  final VoidCallback onTap;

  const _TodayShiftCard({
    required this.summary,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius:
      BorderRadius.circular(14),
      child: InkWell(
        borderRadius:
        BorderRadius.circular(14),
        onTap: onTap,
        child: _WhiteCard(
          child: Row(
            children: [
              CircleAvatar(
                radius: 23,
                backgroundColor:
                AppColors
                    .primaryLight,
                child:
                const Icon(
                  Icons
                      .work_history_rounded,
                  color:
                  AppColors
                      .primaryDark,
                  size: 22,
                ),
              ),

              const SizedBox(
                width: 13,
              ),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment
                      .start,
                  children: [
                    const Text(
                      'Today Shift',
                      style:
                      TextStyle(
                        color:
                        AppColors
                            .textSoft,
                        fontSize: 12,
                        fontWeight:
                        FontWeight
                            .w700,
                      ),
                    ),

                    const SizedBox(
                      height: 4,
                    ),

                    Text(
                      summary
                          .shiftName,
                      style:
                      const TextStyle(
                        color:
                        AppColors
                            .textDark,
                        fontSize: 16,
                        fontWeight:
                        FontWeight
                            .w900,
                      ),
                    ),

                    const SizedBox(
                      height: 4,
                    ),

                    Text(
                      '${summary.shiftTime} • ${summary.shiftLocation}',
                      style:
                      const TextStyle(
                        color:
                        AppColors
                            .textSoft,
                        fontSize: 12,
                        fontWeight:
                        FontWeight
                            .w600,
                      ),
                    ),
                  ],
                ),
              ),

              const Icon(
                Icons
                    .chevron_right_rounded,
                color:
                AppColors.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickActions
    extends StatelessWidget {
  final ValueChanged<int>?
  onOpenTab;

  final VoidCallback onPayslipTap;

  const _QuickActions({
    this.onOpenTab,
    required this.onPayslipTap,
  });

  @override
  Widget build(BuildContext context) {
    final actions = [
      _QuickActionData(
        title: 'Clock',
        icon:
        Icons.fingerprint_rounded,
        color:
        AppColors.primaryDark,
        tabIndex: 2,
      ),
      _QuickActionData(
        title: 'Request',
        icon:
        Icons.assignment_rounded,
        color:
        AppColors.statusLeave,
        tabIndex: 3,
      ),
      _QuickActionData(
        title: 'Attendance',
        icon:
        Icons.fact_check_rounded,
        color:
        AppColors.statusPresent,
        tabIndex: 1,
      ),
      _QuickActionData(
        title: 'Payslip',
        icon:
        Icons.payments_rounded,
        color:
        AppColors.statusLate,
      ),
    ];

    return Column(
      crossAxisAlignment:
      CrossAxisAlignment.start,
      children: [
        const _SectionHeader(
          title: 'Quick Actions',
          action: '',
        ),

        const SizedBox(
          height: 10,
        ),

        Row(
          children:
          List.generate(
            actions.length,
                (index) {
              final action =
              actions[index];

              final isLast =
                  index ==
                      actions.length -
                          1;

              return [
                Expanded(
                  child:
                  _QuickActionButton(
                    action: action,
                    onTap: () {
                      if (action
                          .tabIndex !=
                          null) {
                        onOpenTab?.call(
                          action
                              .tabIndex!,
                        );

                        return;
                      }

                      onPayslipTap();
                    },
                  ),
                ),

                if (!isLast)
                  const SizedBox(
                    width: 10,
                  ),
              ];
            },
          )
              .expand(
                (widget) =>
            widget,
          )
              .toList(),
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

class _QuickActionButton
    extends StatelessWidget {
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
      borderRadius:
      BorderRadius.circular(16),
      child: InkWell(
        borderRadius:
        BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          height: 90,
          padding:
          const EdgeInsets
              .symmetric(
            horizontal: 6,
            vertical: 12,
          ),
          decoration: BoxDecoration(
            borderRadius:
            BorderRadius.circular(
              16,
            ),
            border: Border.all(
              color:
              AppColors.border
                  .withValues(
                alpha: 0.85,
              ),
            ),
            boxShadow: [
              BoxShadow(
                color:
                Colors.black
                    .withValues(
                  alpha: 0.025,
                ),
                blurRadius: 12,
                offset:
                const Offset(
                  0,
                  6,
                ),
              ),
            ],
          ),
          child: Center(
            child: Column(
              mainAxisSize:
              MainAxisSize.min,
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration:
                  BoxDecoration(
                    color:
                    action.color
                        .withValues(
                      alpha: 0.12,
                    ),
                    shape:
                    BoxShape.circle,
                  ),
                  child: Icon(
                    action.icon,
                    color:
                    action.color,
                    size: 20,
                  ),
                ),

                const SizedBox(
                  height: 8,
                ),

                FittedBox(
                  fit:
                  BoxFit.scaleDown,
                  child: Text(
                    action.title,
                    maxLines: 1,
                    textAlign:
                    TextAlign.center,
                    style:
                    const TextStyle(
                      color:
                      AppColors
                          .textDark,
                      fontSize: 11,
                      fontWeight:
                      FontWeight
                          .w900,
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

class _MonthlyOverviewCard
    extends StatelessWidget {
  final AttendanceSummaryModel summary;

  const _MonthlyOverviewCard({
    required this.summary,
  });

  @override
  Widget build(BuildContext context) {
    return _WhiteCard(
      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          const Text(
            'Monthly Overview',
            style:
            TextStyle(
              color:
              AppColors.textDark,
              fontSize: 17,
              fontWeight:
              FontWeight.w900,
            ),
          ),

          const SizedBox(
            height: 16,
          ),

          Row(
            children: [
              Expanded(
                child:
                _OverviewItem(
                  value:
                  summary
                      .presentCount
                      .toString(),
                  label:
                  'Present',
                  color:
                  AppColors
                      .statusPresent,
                  softColor:
                  AppColors
                      .statusPresentSoft,
                ),
              ),

              Expanded(
                child:
                _OverviewItem(
                  value:
                  summary
                      .lateCount
                      .toString(),
                  label: 'Late',
                  color:
                  AppColors
                      .statusLate,
                  softColor:
                  AppColors
                      .statusLateSoft,
                ),
              ),

              Expanded(
                child:
                _OverviewItem(
                  value:
                  summary
                      .leaveCount
                      .toString(),
                  label:
                  'Leave',
                  color:
                  AppColors
                      .statusLeave,
                  softColor:
                  AppColors
                      .statusLeaveSoft,
                ),
              ),

              Expanded(
                child:
                _OverviewItem(
                  value:
                  summary
                      .absentCount
                      .toString(),
                  label:
                  'Absent',
                  color:
                  AppColors
                      .statusAbsent,
                  softColor:
                  AppColors
                      .statusAbsentSoft,
                ),
              ),
            ],
          ),

          const SizedBox(
            height: 16,
          ),

          Container(
            width: double.infinity,
            padding:
            const EdgeInsets.all(
              13,
            ),
            decoration: BoxDecoration(
              color:
              AppColors.primaryLight,
              borderRadius:
              BorderRadius.circular(
                10,
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons
                      .beach_access_rounded,
                  color:
                  AppColors
                      .primaryDark,
                  size: 19,
                ),

                const SizedBox(
                  width: 9,
                ),

                Expanded(
                  child: Text(
                    '${summary.remainingLeave} days remaining leave available',
                    style:
                    const TextStyle(
                      color:
                      AppColors
                          .primaryDark,
                      fontSize: 12,
                      fontWeight:
                      FontWeight
                          .w900,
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

class _OverviewItem
    extends StatelessWidget {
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
    return Column(
      children: [
        CircleAvatar(
          radius: 22,
          backgroundColor:
          softColor,
          child: Text(
            value,
            style:
            TextStyle(
              color: color,
              fontSize: 15,
              fontWeight:
              FontWeight.w900,
            ),
          ),
        ),

        const SizedBox(
          height: 7,
        ),

        Text(
          label,
          style:
          const TextStyle(
            color:
            AppColors.textSoft,
            fontSize: 11,
            fontWeight:
            FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _AnnouncementList extends StatelessWidget {
  final List<AnnouncementModel> items;

  const _AnnouncementList({
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const _WhiteCard(
        child: Center(
          child: Padding(
            padding: EdgeInsets.symmetric(
              vertical: 8,
            ),
            child: Column(
              children: [
                Icon(
                  Icons.campaign_outlined,
                  color: AppColors.textMuted,
                  size: 34,
                ),
                SizedBox(height: 10),
                Text(
                  'No announcements yet.',
                  style: TextStyle(
                    color: AppColors.textSoft,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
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
        final style = _announcementStyle(
          item.priority,
        );

        return Padding(
          padding: const EdgeInsets.only(
            bottom: 6,
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(
              16,
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(
                16,
              ),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) =>
                        AnnouncementDetailPage(
                          announcement: item,
                        ),
                  ),
                );
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 13,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius:
                  BorderRadius.circular(
                    16,
                  ),
                  border: Border.all(
                    color: style.color.withValues(
                      alpha: 0.25,
                    ),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(
                        alpha: 0.025,
                      ),
                      blurRadius: 12,
                      offset: const Offset(
                        0,
                        6,
                      ),
                    ),
                  ],
                ),
                child: Row(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: style.softColor,
                        shape: BoxShape.circle,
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
                        crossAxisAlignment:
                        CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  item.title,
                                  maxLines: 1,
                                  overflow:
                                  TextOverflow
                                      .ellipsis,
                                  style:
                                  const TextStyle(
                                    color:
                                    AppColors
                                        .textDark,
                                    fontSize: 13,
                                    fontWeight:
                                    FontWeight
                                        .w900,
                                  ),
                                ),
                              ),
                              if (item.priority
                                  .toLowerCase() !=
                                  'normal')
                                Container(
                                  margin:
                                  const EdgeInsets
                                      .only(
                                    left: 8,
                                  ),
                                  padding:
                                  const EdgeInsets
                                      .symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration:
                                  BoxDecoration(
                                    color:
                                    style
                                        .softColor,
                                    borderRadius:
                                    BorderRadius
                                        .circular(
                                      999,
                                    ),
                                  ),
                                  child: Text(
                                    _priorityLabel(
                                      item.priority,
                                    ),
                                    style: TextStyle(
                                      color:
                                      style.color,
                                      fontSize: 9,
                                      fontWeight:
                                      FontWeight
                                          .w900,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(
                            height: 5,
                          ),
                          Text(
                            item.message,
                            maxLines: 3,
                            overflow:
                            TextOverflow
                                .ellipsis,
                            style:
                            const TextStyle(
                              color:
                              AppColors
                                  .textSoft,
                              fontSize: 11,
                              height: 1.45,
                              fontWeight:
                              FontWeight
                                  .w600,
                            ),
                          ),
                          if (item.createdAt !=
                              null) ...[
                            const SizedBox(
                              height: 8,
                            ),
                            Text(
                              _formatAnnouncementDate(
                                item.createdAt!,
                              ),
                              style:
                              const TextStyle(
                                color:
                                AppColors
                                    .textMuted,
                                fontSize: 10,
                                fontWeight:
                                FontWeight
                                    .w600,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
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

_AnnouncementStyle _announcementStyle(
    String priority,
    ) {
  switch (
  priority.toLowerCase()) {
    case 'urgent':
      return _AnnouncementStyle(
        color:
        AppColors.statusRejected,
        softColor:
        AppColors
            .statusRejectedSoft,
        icon:
        Icons
            .warning_amber_rounded,
      );

    case 'important':
      return _AnnouncementStyle(
        color:
        AppColors.statusLate,
        softColor:
        AppColors
            .statusLateSoft,
        icon:
        Icons
            .priority_high_rounded,
      );

    default:
      return const _AnnouncementStyle(
        color:
        AppColors.primaryDark,
        softColor:
        AppColors.primaryLight,
        icon:
        Icons.campaign_rounded,
      );
  }
}

String _priorityLabel(
    String priority,
    ) {
  switch (
  priority.toLowerCase()) {
    case 'urgent':
      return 'URGENT';

    case 'important':
      return 'IMPORTANT';

    default:
      return 'NORMAL';
  }
}

String _formatAnnouncementDate(
    DateTime date,
    ) {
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

  final localDate =
  date.toLocal();

  return '${localDate.day} '
      '${months[localDate.month - 1]} '
      '${localDate.year}';
}

class _RecentAttendanceCard
    extends StatelessWidget {
  final AttendanceLogModel item;

  const _RecentAttendanceCard({
    required this.item,
  });

  @override
  Widget build(BuildContext context) {
    final statusColor =
    AppColors.statusColor(
      item.status,
    );

    final statusSoftColor =
    AppColors.statusSoftColor(
      item.status,
    );

    return _WhiteCard(
      child: Row(
        children: [
          Container(
            width: 54,
            height: 62,
            decoration:
            BoxDecoration(
              color: statusColor,
              borderRadius:
              BorderRadius.circular(
                14,
              ),
            ),
            child: Column(
              mainAxisAlignment:
              MainAxisAlignment
                  .center,
              children: [
                Text(
                  item.date,
                  style:
                  const TextStyle(
                    color:
                    Colors.white,
                    fontSize: 21,
                    fontWeight:
                    FontWeight
                        .w900,
                  ),
                ),

                Text(
                  item.day,
                  style:
                  const TextStyle(
                    color:
                    Colors.white,
                    fontSize: 11,
                    fontWeight:
                    FontWeight
                        .w700,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(
            width: 13,
          ),

          Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment
                  .start,
              children: [
                Row(
                  children: [
                    _MiniTime(
                      label: 'In',
                      value:
                      item.checkIn,
                    ),

                    const SizedBox(
                      width: 16,
                    ),

                    _MiniTime(
                      label: 'Out',
                      value:
                      item.checkOut,
                    ),

                    const SizedBox(
                      width: 16,
                    ),

                    _MiniTime(
                      label:
                      'Total',
                      value:
                      item.totalHours,
                    ),
                  ],
                ),

                const SizedBox(
                  height: 8,
                ),

                Row(
                  children: [
                    const Icon(
                      Icons
                          .location_on_rounded,
                      size: 14,
                      color:
                      AppColors
                          .textSoft,
                    ),

                    const SizedBox(
                      width: 4,
                    ),

                    Expanded(
                      child: Text(
                        item.location,
                        maxLines: 1,
                        overflow:
                        TextOverflow
                            .ellipsis,
                        style:
                        const TextStyle(
                          color:
                          AppColors
                              .textSoft,
                          fontSize:
                          11,
                          fontWeight:
                          FontWeight
                              .w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(
            width: 8,
          ),

          Container(
            padding:
            const EdgeInsets
                .symmetric(
              horizontal: 9,
              vertical: 6,
            ),
            decoration:
            BoxDecoration(
              color:
              statusSoftColor,
              borderRadius:
              BorderRadius.circular(
                999,
              ),
            ),
            child: Text(
              item.status,
              style:
              TextStyle(
                color:
                statusColor,
                fontSize: 10,
                fontWeight:
                FontWeight
                    .w900,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniTime
    extends StatelessWidget {
  final String label;
  final String value;

  const _MiniTime({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment:
      CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style:
          const TextStyle(
            color:
            AppColors.textDark,
            fontSize: 13,
            fontWeight:
            FontWeight.w900,
          ),
        ),

        const SizedBox(
          height: 2,
        ),

        Text(
          label,
          style:
          const TextStyle(
            color:
            AppColors.textSoft,
            fontSize: 10,
            fontWeight:
            FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _WhiteCard
    extends StatelessWidget {
  final Widget child;

  const _WhiteCard({
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width:
      double.infinity,
      padding:
      const EdgeInsets.all(16),
      decoration:
      BoxDecoration(
        color:
        AppColors.surface,
        borderRadius:
        BorderRadius.circular(14),
        border:
        Border.all(
          color:
          AppColors.border
              .withValues(
            alpha: 0.7,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color:
            Colors.black
                .withValues(
              alpha: 0.035,
            ),
            blurRadius: 16,
            offset:
            const Offset(
              0,
              8,
            ),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _SectionHeader
    extends StatelessWidget {
  final String title;
  final String action;

  final VoidCallback?
  onActionTap;

  const _SectionHeader({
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
            style:
            const TextStyle(
              fontSize: 18,
              fontWeight:
              FontWeight.w900,
              color:
              AppColors.textDark,
            ),
          ),
        ),

        if (action.isNotEmpty)
          InkWell(
            borderRadius:
            BorderRadius.circular(
              8,
            ),
            onTap:
            onActionTap,
            child: Padding(
              padding:
              const EdgeInsets
                  .symmetric(
                horizontal: 4,
                vertical: 4,
              ),
              child: Text(
                action,
                style:
                const TextStyle(
                  color:
                  AppColors
                      .primaryDark,
                  fontSize: 12,
                  fontWeight:
                  FontWeight
                      .w900,
                ),
              ),
            ),
          ),
      ],
    );
  }
}