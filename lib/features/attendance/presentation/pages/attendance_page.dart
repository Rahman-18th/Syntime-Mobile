import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../data/models/attendance_record_model.dart';
import '../../data/repositories/attendance_repository.dart';

class AttendancePage extends StatefulWidget {
  const AttendancePage({super.key});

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
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadAttendance();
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
      return const Center(
        child: CircularProgressIndicator(),
      );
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
            const _PageTitle(),

            const SizedBox(height: 22),

            _MonthSelector(
              month: _monthLabel(
                _selectedMonth,
              ),
              onPrevious: () async {
                setState(() {
                  _selectedMonth = DateTime(
                    _selectedMonth.year,
                    _selectedMonth.month - 1,
                  );

                  selectedFilter =
                  'This Month';
                });

                await _loadAttendance();
              },
              onNext: () async {
                setState(() {
                  _selectedMonth = DateTime(
                    _selectedMonth.year,
                    _selectedMonth.month + 1,
                  );

                  selectedFilter =
                  'This Month';
                });

                await _loadAttendance();
              },
            ),

            const SizedBox(height: 18),

            _AttendanceSummaryGrid(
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

            _FilterChips(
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
                      fontSize: 20,
                      fontWeight:
                      FontWeight.w900,
                      color:
                      AppColors.textDark,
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
              const _EmptyAttendance()
            else
              ...records.map(
                    (item) => Padding(
                  padding:
                  const EdgeInsets
                      .only(
                    bottom: 8,
                  ),
                  child:
                  _AttendanceRecordCard(
                    item: item,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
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

class _PageTitle extends StatelessWidget {
  const _PageTitle();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        children: [
          Text(
            'Attendance',
            style: TextStyle(
              fontSize: 21,
              fontWeight:
              FontWeight.w900,
              color:
              AppColors.textDark,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Track your attendance records and monthly summary',
            textAlign:
            TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              fontWeight:
              FontWeight.w600,
              color:
              AppColors.textSoft,
            ),
          ),
        ],
      ),
    );
  }
}

class _MonthSelector
    extends StatelessWidget {
  final String month;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  const _MonthSelector({
    required this.month,
    required this.onPrevious,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding:
      const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius:
        BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black
                .withValues(
              alpha: 0.04,
            ),
            blurRadius: 16,
            offset:
            const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          _CircleIconButton(
            icon:
            Icons.chevron_left_rounded,
            onTap: onPrevious,
          ),
          Expanded(
            child: Column(
              children: [
                Text(
                  month,
                  textAlign:
                  TextAlign.center,
                  style:
                  const TextStyle(
                    fontSize: 17,
                    fontWeight:
                    FontWeight.w900,
                    color:
                    AppColors.textDark,
                  ),
                ),
                const SizedBox(
                  height: 4,
                ),
                const Text(
                  'Monthly attendance period',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight:
                    FontWeight.w600,
                    color:
                    AppColors.textSoft,
                  ),
                ),
              ],
            ),
          ),
          _CircleIconButton(
            icon:
            Icons.chevron_right_rounded,
            onTap: onNext,
          ),
        ],
      ),
    );
  }
}

class _CircleIconButton
    extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _CircleIconButton({
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius:
      BorderRadius.circular(18),
      onTap: onTap,
      child: CircleAvatar(
        radius: 17,
        backgroundColor:
        AppColors.primaryLight,
        child: Icon(
          icon,
          color:
          AppColors.primaryDark,
          size: 22,
        ),
      ),
    );
  }
}

class _AttendanceSummaryGrid
    extends StatelessWidget {
  final int presentCount;
  final int lateCount;
  final int absentCount;
  final int leaveCount;

  const _AttendanceSummaryGrid({
    required this.presentCount,
    required this.lateCount,
    required this.absentCount,
    required this.leaveCount,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _SummaryCard(
                value:
                presentCount.toString(),
                label: 'Present',
                icon:
                Icons.check_circle_rounded,
                color:
                AppColors.statusPresent,
                softColor:
                AppColors.statusPresentSoft,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _SummaryCard(
                value:
                lateCount.toString(),
                label: 'Late',
                icon: Icons
                    .access_time_filled_rounded,
                color:
                AppColors.statusLate,
                softColor:
                AppColors.statusLateSoft,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _SummaryCard(
                value:
                absentCount.toString(),
                label: 'Absent',
                icon:
                Icons.cancel_rounded,
                color:
                AppColors.statusAbsent,
                softColor:
                AppColors.statusAbsentSoft,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _SummaryCard(
                value:
                leaveCount.toString(),
                label: 'Leave',
                icon:
                Icons.event_busy_rounded,
                color:
                AppColors.statusLeave,
                softColor:
                AppColors.statusLeaveSoft,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _SummaryCard
    extends StatelessWidget {
  final String value;
  final String label;
  final IconData icon;
  final Color color;
  final Color softColor;

  const _SummaryCard({
    required this.value,
    required this.label,
    required this.icon,
    required this.color,
    required this.softColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding:
      const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius:
        BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black
                .withValues(
              alpha: 0.04,
            ),
            blurRadius: 16,
            offset:
            const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor:
            softColor,
            child: Icon(
              icon,
              color: color,
              size: 19,
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment:
            CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style:
                const TextStyle(
                  fontSize: 22,
                  fontWeight:
                  FontWeight.w900,
                  color:
                  AppColors.textDark,
                ),
              ),
              const SizedBox(
                height: 2,
              ),
              Text(
                label,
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
        ],
      ),
    );
  }
}

class _FilterChips
    extends StatelessWidget {
  final List<String> filters;
  final String selectedFilter;
  final ValueChanged<String>
  onChanged;

  const _FilterChips({
    required this.filters,
    required this.selectedFilter,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection:
        Axis.horizontal,
        itemCount: filters.length,
        separatorBuilder:
            (context, index) =>
        const SizedBox(
          width: 10,
        ),
        itemBuilder:
            (context, index) {
          final filter =
          filters[index];

          final isActive =
              selectedFilter ==
                  filter;

          return InkWell(
            borderRadius:
            BorderRadius.circular(
              999,
            ),
            onTap: () =>
                onChanged(filter),
            child: Container(
              padding:
              const EdgeInsets
                  .symmetric(
                horizontal: 16,
              ),
              alignment:
              Alignment.center,
              decoration:
              BoxDecoration(
                color: isActive
                    ? AppColors
                    .primaryDark
                    : AppColors
                    .surface,
                borderRadius:
                BorderRadius
                    .circular(
                  999,
                ),
                border:
                Border.all(
                  color: isActive
                      ? AppColors
                      .primaryDark
                      : AppColors
                      .border,
                ),
              ),
              child: Text(
                filter,
                style:
                TextStyle(
                  fontSize: 12,
                  fontWeight:
                  FontWeight.w900,
                  color: isActive
                      ? Colors.white
                      : AppColors
                      .textSoft,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _AttendanceRecordCard
    extends StatelessWidget {
  final AttendanceRecordModel item;

  const _AttendanceRecordCard({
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

    return Container(
      padding:
      const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius:
        BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black
                .withValues(
              alpha: 0.04,
            ),
            blurRadius: 16,
            offset:
            const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          Container(
            width: 62,
            height: 74,
            decoration:
            BoxDecoration(
              color: statusColor,
              borderRadius:
              BorderRadius.circular(
                10,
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
                    fontSize: 23,
                    fontWeight:
                    FontWeight.w900,
                    color:
                    Colors.white,
                  ),
                ),
                Text(
                  item.day,
                  style:
                  const TextStyle(
                    fontSize: 12,
                    color:
                    Colors.white,
                    fontWeight:
                    FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment
                  .start,
              children: [
                Row(
                  children: [
                    _TimeColumn(
                      label:
                      'Check In',
                      value:
                      item.checkIn,
                    ),

                    const SizedBox(
                      width: 20,
                    ),

                    _TimeColumn(
                      label:
                      'Check Out',
                      value:
                      item.checkOut,
                    ),

                    const Spacer(),

                    _StatusBadge(
                      status:
                      item.status,
                      color:
                      statusColor,
                      softColor:
                      statusSoftColor,
                    ),
                  ],
                ),

                const SizedBox(
                  height: 12,
                ),

                Row(
                  children: [
                    const Icon(
                      Icons
                          .schedule_rounded,
                      size: 15,
                      color:
                      AppColors
                          .textSoft,
                    ),

                    const SizedBox(
                      width: 5,
                    ),

                    Text(
                      item.totalHours,
                      style:
                      const TextStyle(
                        fontSize: 12,
                        color:
                        AppColors
                            .textDark,
                        fontWeight:
                        FontWeight
                            .w900,
                      ),
                    ),

                    const SizedBox(
                      width: 14,
                    ),

                    const Icon(
                      Icons
                          .location_on_rounded,
                      size: 15,
                      color:
                      AppColors
                          .textSoft,
                    ),

                    const SizedBox(
                      width: 5,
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
                          fontSize: 12,
                          color:
                          AppColors
                              .textSoft,
                          fontWeight:
                          FontWeight
                              .w600,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(
                  height: 8,
                ),

                Container(
                  width:
                  double.infinity,
                  padding:
                  const EdgeInsets
                      .symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  decoration:
                  BoxDecoration(
                    color:
                    AppColors
                        .background,
                    borderRadius:
                    BorderRadius
                        .circular(
                      12,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        item.lateMinutes >
                            0
                            ? Icons
                            .info_rounded
                            : Icons
                            .notes_rounded,
                        size: 15,
                        color: item
                            .lateMinutes >
                            0
                            ? AppColors
                            .statusLate
                            : AppColors
                            .textSoft,
                      ),

                      const SizedBox(
                        width: 6,
                      ),

                      Expanded(
                        child: Text(
                          item.note,
                          style:
                          const TextStyle(
                            fontSize: 11,
                            color:
                            AppColors
                                .textSoft,
                            fontWeight:
                            FontWeight
                                .w700,
                          ),
                        ),
                      ),
                    ],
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

class _StatusBadge
    extends StatelessWidget {
  final String status;
  final Color color;
  final Color softColor;

  const _StatusBadge({
    required this.status,
    required this.color,
    required this.softColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding:
      const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: softColor,
        borderRadius:
        BorderRadius.circular(999),
      ),
      child: Text(
        status,
        style: TextStyle(
          fontSize: 11,
          fontWeight:
          FontWeight.w900,
          color: color,
        ),
      ),
    );
  }
}

class _TimeColumn
    extends StatelessWidget {
  final String label;
  final String value;

  const _TimeColumn({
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
            fontSize: 15,
            fontWeight:
            FontWeight.w900,
            color:
            AppColors.textDark,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          label,
          style:
          const TextStyle(
            fontSize: 11,
            color:
            AppColors.textSoft,
            fontWeight:
            FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _EmptyAttendance
    extends StatelessWidget {
  const _EmptyAttendance();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding:
      const EdgeInsets.symmetric(
        vertical: 32,
        horizontal: 20,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius:
        BorderRadius.circular(12),
      ),
      child: const Column(
        children: [
          Icon(
            Icons
                .event_available_outlined,
            size: 42,
            color: AppColors.textSoft,
          ),
          SizedBox(height: 10),
          Text(
            'No attendance records yet.',
            textAlign:
            TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              fontWeight:
              FontWeight.w700,
              color:
              AppColors.textSoft,
            ),
          ),
        ],
      ),
    );
  }
}