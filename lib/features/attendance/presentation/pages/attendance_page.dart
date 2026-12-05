import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_design_system.dart';
import '../../../../shared/widgets/app_design_widgets.dart';
import '../../data/models/attendance_record_model.dart';
import '../../data/repositories/attendance_repository.dart';
import '../widgets/attendance_page_widgets.dart';

class AttendancePage extends StatefulWidget {
  final bool isActive;
  final ValueListenable<int>? refreshTrigger;

  const AttendancePage({
    super.key,
    this.isActive = true,
    this.refreshTrigger,
  });

  @override
  State<AttendancePage> createState() => _AttendancePageState();
}

class _AttendancePageState extends State<AttendancePage> {
  final AttendanceRepository _repository = const AttendanceRepository();

  DateTime _selectedMonth = DateTime(
    DateTime.now().year,
    DateTime.now().month,
  );

  String selectedFilter = 'This Month';

  final List<String> filters = const [
    'This Month',
    'Last Month',
    'All',
  ];

  List<AttendanceRecordModel> _records = [];

  bool _isLoading = true;
  bool _hasLoadedInitial = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    widget.refreshTrigger?.addListener(_handleExternalRefresh);
    if (widget.isActive) {
      _hasLoadedInitial = true;
      _loadAttendance();
    }
  }

  @override
  void didUpdateWidget(covariant AttendancePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshTrigger != widget.refreshTrigger) {
      oldWidget.refreshTrigger?.removeListener(_handleExternalRefresh);
      widget.refreshTrigger?.addListener(_handleExternalRefresh);
    }
    if (widget.isActive && !_hasLoadedInitial) {
      _hasLoadedInitial = true;
      _loadAttendance();
    }
  }

  @override
  void dispose() {
    widget.refreshTrigger?.removeListener(_handleExternalRefresh);
    super.dispose();
  }

  void _handleExternalRefresh() {
    if (_hasLoadedInitial && mounted) {
      _loadAttendance();
    }
  }

  Future<void> _loadAttendance() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final records = await _repository.getAttendanceRecords(
        month: selectedFilter == 'All' ? null : _selectedMonth.month,
        year: selectedFilter == 'All' ? null : _selectedMonth.year,
      );

      if (!mounted) return;

      setState(() {
        _records = records;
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
        onRetry: _loadAttendance,
      );
    }

    final records = _getFilteredRecords();

    final presentCount = _countByStatus(records, 'Present');
    final lateCount = _countByStatus(records, 'Late');
    final absentCount = _countByStatus(records, 'Absent');
    final leaveCount = _countByStatus(records, 'Leave');
    final recordCountLabel =
        '${records.length} ${records.length == 1 ? 'record' : 'records'}';

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: _loadAttendance,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          16,
          16,
          16,
          AppSpacing.navClearance,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AttendancePageTitle(),
            const SizedBox(height: 18),
            AttendanceMonthSelector(
              month: _monthLabel(_selectedMonth),
              onPrevious: () async {
                final nextMonth = DateTime(
                  _selectedMonth.year,
                  _selectedMonth.month - 1,
                );
                setState(() {
                  _selectedMonth = nextMonth;
                  selectedFilter = _resolveFilterForMonth(nextMonth);
                });

                await _loadAttendance();
              },
              onNext: () async {
                final nextMonth = DateTime(
                  _selectedMonth.year,
                  _selectedMonth.month + 1,
                );
                setState(() {
                  _selectedMonth = nextMonth;
                  selectedFilter = _resolveFilterForMonth(nextMonth);
                });

                await _loadAttendance();
              },
            ),
            const SizedBox(height: 16),
            AttendanceSummaryGrid(
              presentCount: presentCount,
              lateCount: lateCount,
              absentCount: absentCount,
              leaveCount: leaveCount,
            ),
            const SizedBox(height: 16),
            AttendanceFilterChips(
              filters: filters,
              selectedFilter: selectedFilter,
              onChanged: (value) async {
                setState(() {
                  selectedFilter = value;

                  if (value == 'This Month') {
                    _selectedMonth = DateTime(
                      DateTime.now().year,
                      DateTime.now().month,
                    );
                  }

                  if (value == 'Last Month') {
                    _selectedMonth = DateTime(
                      DateTime.now().year,
                      DateTime.now().month - 1,
                    );
                  }
                });

                await _loadAttendance();
              },
            ),
            const SizedBox(height: 20),
            SectionHeader(
              icon: PhosphorIconsDuotone.listChecks,
              title: 'Attendance Records',
              actionLabel: recordCountLabel,
            ),
            const SizedBox(height: 12),
            if (records.isEmpty)
              const AttendanceEmptyView()
            else
              ...records.map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: AttendanceRecordCard(item: item),
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _resolveFilterForMonth(DateTime target) {
    final now = DateTime.now();
    final thisMonth = DateTime(now.year, now.month);
    final lastMonth = DateTime(now.year, now.month - 1);

    if (target.year == thisMonth.year && target.month == thisMonth.month) {
      return 'This Month';
    }

    if (target.year == lastMonth.year && target.month == lastMonth.month) {
      return 'Last Month';
    }

    return 'Custom';
  }

  List<AttendanceRecordModel> _getFilteredRecords() {
    if (selectedFilter == 'All') {
      return _records;
    }

    DateTime targetMonth;

    if (selectedFilter == 'Last Month') {
      targetMonth = DateTime(
        DateTime.now().year,
        DateTime.now().month - 1,
      );
    } else {
      targetMonth = _selectedMonth;
    }

    return _records.where((item) {
      final date = item.rawDate;

      if (date == null) {
        return false;
      }

      return date.year == targetMonth.year && date.month == targetMonth.month;
    }).toList();
  }

  String _monthLabel(DateTime date) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    return '${months[date.month - 1]} ${date.year}';
  }

  int _countByStatus(
    List<AttendanceRecordModel> records,
    String status,
  ) {
    return records.where((item) => item.status == status).length;
  }
}
