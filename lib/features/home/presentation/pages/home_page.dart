import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../../app/app_routes.dart';
import '../../../../core/constants/app_colors.dart';
import '../../data/models/announcement_model.dart';
import '../../data/models/attendance_log_model.dart';
import '../../data/models/attendance_summary_model.dart';
import '../../data/repositories/home_repository.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../shared/widgets/app_surface_card.dart';
import '../widgets/home_page_widgets.dart';

class HomePage extends StatefulWidget {
  final ValueChanged<int>? onOpenTab;
  final ValueListenable<int>? refreshTrigger;

  const HomePage({
    super.key,
    this.onOpenTab,
    this.refreshTrigger,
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

    widget.refreshTrigger?.addListener(_handleExternalRefresh);
    _loadDashboard();
  }

  @override
  void didUpdateWidget(covariant HomePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshTrigger != widget.refreshTrigger) {
      oldWidget.refreshTrigger?.removeListener(_handleExternalRefresh);
      widget.refreshTrigger?.addListener(_handleExternalRefresh);
    }
  }

  @override
  void dispose() {
    widget.refreshTrigger?.removeListener(_handleExternalRefresh);
    super.dispose();
  }

  void _handleExternalRefresh() {
    if (mounted) {
      _loadDashboard();
    }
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
      return const AppPageLoadingView();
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
            HomeHeader(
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

            HomeTodayAttendanceCard(
              summary: summary,
              onClockTap: () {
                widget.onOpenTab?.call(2);
              },
            ),

            const SizedBox(
              height: 16,
            ),

            HomeTodayShiftCard(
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

            HomeQuickActions(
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

            HomeMonthlyOverviewCard(
              summary: summary,
            ),

            const SizedBox(
              height: 18,
            ),

            HomeSectionHeader(
              title: AppL10n.t(context, 'nav_home') == 'Beranda'
                  ? 'Pengumuman HR'
                  : 'HR Announcement',
              action: _announcements.isEmpty
                  ? ''
                  : '${_announcements.length}',
            ),

            const SizedBox(
              height: 12,
            ),

            HomeAnnouncementList(
              items:
              _announcements,
            ),

            const SizedBox(
              height: 18,
            ),

            HomeSectionHeader(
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
              const HomeWhiteCard(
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
                  HomeRecentAttendanceCard(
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

