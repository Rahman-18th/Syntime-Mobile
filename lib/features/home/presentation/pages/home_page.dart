import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../../../../app/app_routes.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_design_system.dart';
import '../../../../shared/widgets/app_design_widgets.dart';
import '../../data/models/announcement_model.dart';
import '../../data/models/attendance_log_model.dart';
import '../../data/models/attendance_summary_model.dart';
import '../../data/repositories/home_repository.dart';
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
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final HomeRepository _repository = const HomeRepository();

  AttendanceSummaryModel? _summary;
  List<AttendanceLogModel> _attendanceLogs = [];
  List<AnnouncementModel> _announcements = [];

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

      final summary = results[0] as AttendanceSummaryModel;
      final attendanceLogs = results[1] as List<AttendanceLogModel>;
      final announcements = results[2] as List<AnnouncementModel>;

      if (!mounted) return;

      setState(() {
        _summary = summary;
        _attendanceLogs = attendanceLogs;
        _announcements = announcements;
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
    if (_isLoading) {
      return const AppPageLoadingView();
    }

    if (_errorMessage != null) {
      return ErrorState(
        message: _errorMessage!,
        retryLabel: AppL10n.t(context, 'retry'),
        onRetry: _loadDashboard,
      );
    }

    final summary = _summary!;
    final isIndonesian = AppL10n.t(context, 'nav_home') == 'Beranda';
    final noticeCountText = _announcements.isEmpty
        ? ''
        : '${_announcements.length} ${_announcements.length == 1 ? 'notice' : 'notices'}';

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: _loadDashboard,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: AppSpacing.navClearance),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            HomeCurvedHeroSection(
              summary: summary,
              onNotificationTap: () async {
                await Navigator.of(context).pushNamed(
                  AppRoutes.notifications,
                );

                if (!mounted) return;
                await _loadDashboard();
              },
              onShiftTap: () {
                Navigator.of(context).pushNamed(
                  AppRoutes.scheduleDetail,
                );
              },
              onClockTap: () {
                widget.onOpenTab?.call(2);
              },
            ),
            const SizedBox(height: 18),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  HomeQuickActions(
                    onOpenTab: widget.onOpenTab,
                    onScheduleTap: () {
                      Navigator.of(context).pushNamed(
                        AppRoutes.scheduleDetail,
                      );
                    },
                    onPayslipTap: () async {
                      await Navigator.of(context).pushNamed(
                        AppRoutes.payslip,
                      );

                      if (!mounted) return;
                      await _loadDashboard();
                    },
                  ),
                  const SizedBox(height: 20),
                  HomeMonthlyOverviewCard(summary: summary),
                  const SizedBox(height: 20),
                  SectionHeader(
                    icon: PhosphorIconsDuotone.megaphoneSimple,
                    title: isIndonesian ? 'Pengumuman HR' : 'HR Announcement',
                    actionLabel: noticeCountText,
                  ),
                  const SizedBox(height: 10),
                  HomeAnnouncementList(items: _announcements),
                  const SizedBox(height: 20),
                  SectionHeader(
                    icon: PhosphorIconsDuotone.clockCounterClockwise,
                    title: isIndonesian ? 'Absensi Terbaru' : 'Recent Attendance',
                    actionLabel: isIndonesian ? 'Lihat semua' : 'See all',
                    onActionTap: () {
                      widget.onOpenTab?.call(1);
                    },
                  ),
                  const SizedBox(height: 10),
                  if (_attendanceLogs.isEmpty)
                    const EmptyState(
                      icon: PhosphorIconsDuotone.calendarCheck,
                      title: 'No attendance history yet.',
                      subtitle: 'Your recent check-in activity will show here.',
                    )
                  else
                    ..._attendanceLogs.map(
                      (item) => HomeRecentAttendanceCard(item: item),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
