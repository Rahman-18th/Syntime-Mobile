import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../shared/widgets/app_surface_card.dart';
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
  State<AttendancePage> createState() =>
      _AttendancePageState();
}

class _AttendancePageState
    extends State<AttendancePage> {
  final AttendanceRepository _repository =
  const AttendanceRepository();

  DateTime _selectedMonth =
  DateTime(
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
      final records =
      await _repository
          .getAttendanceRecords(
        month: selectedFilter == 'All'
            ? null
            : _selectedMonth.month,
        year: selectedFilter == 'All'
            ? null
            : _selectedMonth.year,
      );

      if (!mounted) return;

      setState(() {
        _records = records;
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
          const EdgeInsets.all(24),
          child: Column(
            mainAxisSize:
            MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                size: 48,
                color: AppColors.danger,
              ),
              const SizedBox(height: 12),
              Text(
                _errorMessage!,
                textAlign:
                TextAlign.center,
                style: const TextStyle(
                  color:
                  AppColors.textDark,
                  fontWeight:
                  FontWeight.w700,
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed:
                _loadAttendance,
                child:
                const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    final records = _getFilteredRecords();

    final presentCount =
    _countByStatus(
      records,
      'Present',
    );

    final lateCount =
    _countByStatus(
      records,
      'Late',
    );

    final absentCount =
    _countByStatus(
      records,
      'Absent',
    );

    final leaveCount =
    _countByStatus(
      records,
      'Leave',
    );

    return RefreshIndicator(
      onRefresh: _loadAttendance,
      child: SingleChildScrollView(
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
            const AttendancePageTitle(),

            const SizedBox(height: 22),

            AttendanceMonthSelector(
              month: _monthLabel(
                _selectedMonth,
              ),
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

            const SizedBox(height: 18),

            AttendanceSummaryGrid(
              presentCount:
              presentCount,
              lateCount:
              lateCount,
              absentCount:
              absentCount,
              leaveCount:
              leaveCount,
            ),

            const SizedBox(height: 22),

            AttendanceFilterChips(
              filters: filters,
              selectedFilter:
              selectedFilter,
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

            const SizedBox(height: 24),

            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Attendance Records',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textDark,
                      letterSpacing: -0.2,
                    ),
                  ),
                ),
                Text(
                  '${records.length} records',
                  style:
                  const TextStyle(
                    fontSize: 12,
                    fontWeight:
                    FontWeight.w700,
                    color:
                    AppColors.textSoft,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            if (records.isEmpty)
              const AttendanceEmptyView()
            else
              ...records.map(
                    (item) => Padding(
                  padding:
                  const EdgeInsets
                      .only(
                    bottom: 8,
                  ),
                  child:
                  AttendanceRecordCard(
                    item: item,
                  ),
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

  List<AttendanceRecordModel>
  _getFilteredRecords() {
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

      return date.year == targetMonth.year &&
          date.month == targetMonth.month;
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
    return records
        .where(
          (item) =>
      item.status == status,
    )
        .length;
  }
}

