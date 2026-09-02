import 'dart:io';

import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';

import '../../../../core/constants/app_colors.dart';
import '../../data/models/request_history_model.dart';
import '../../data/models/request_summary_model.dart';
import '../../data/repositories/request_repository.dart';

class RequestPage extends StatefulWidget {
  const RequestPage({super.key});

  @override
  State<RequestPage> createState() => _RequestPageState();
}

class _RequestPageState extends State<RequestPage> {
  final RequestRepository _repository =
      const RequestRepository();

  final TextEditingController reasonController =
      TextEditingController();

  String selectedTab = 'New Request';
  String selectedRequestType = 'Annual Leave';

  String? selectedAttachmentName;
  String? selectedAttachmentPath;

  DateTime startDate = DateTime.now();
  DateTime endDate = DateTime.now();

  RequestSummaryModel? _summary;
  List<RequestHistoryModel> _requestHistory = [];

  bool _isLoading = true;
  bool _isSubmitting = false;

  String? _error;

  @override
  void initState() {
    super.initState();

    _loadRequestData();
  }

  @override
  void dispose() {
    reasonController.dispose();
    super.dispose();
  }

  Future<void> _loadRequestData() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
        _error = null;
      });
    }

    try {
      final results = await Future.wait([
        _repository.getRequestSummary(),
        _repository.getRequestHistory(),
      ]);

      if (!mounted) return;

      setState(() {
        _summary =
            results[0] as RequestSummaryModel;

        _requestHistory =
            results[1] as List<RequestHistoryModel>;

        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _error = error
            .toString()
            .replaceFirst(
              'Exception: ',
              '',
            );

        _isLoading = false;
      });
    }
  }

  String _formatDate(DateTime date) {
    final day =
        date.day.toString().padLeft(2, '0');

    final month =
        date.month.toString().padLeft(2, '0');

    final year =
        date.year.toString();

    return '$day/$month/$year';
  }

  Future<void> _pickAttachment() async {
    final result =
        await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: [
        'pdf',
        'jpg',
        'jpeg',
        'png',
        'doc',
        'docx',
      ],
      allowMultiple: false,
    );

    if (result == null ||
        result.files.isEmpty) {
      return;
    }

    final file = result.files.first;

    if (!mounted) return;

    setState(() {
      selectedAttachmentName =
          file.name;
      selectedAttachmentPath =
          file.path;
    });
  }

  void _removeAttachment() {
    setState(() {
      selectedAttachmentName = null;
      selectedAttachmentPath = null;
    });
  }

  Future<void> _pickStartDate() async {
    final pickedDate =
        await showDatePicker(
      context: context,
      initialDate: startDate,
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data:
              Theme.of(context).copyWith(
            colorScheme:
                Theme.of(context)
                    .colorScheme
                    .copyWith(
                      primary:
                          AppColors.primary,
                      onPrimary:
                          Colors.white,
                      surface:
                          AppColors.surface,
                      onSurface:
                          AppColors.textDark,
                    ),
            datePickerTheme:
                DatePickerThemeData(
              backgroundColor:
                  AppColors.surface,
              shape:
                  RoundedRectangleBorder(
                borderRadius:
                    BorderRadius.circular(
                  18,
                ),
              ),
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedDate == null ||
        !mounted) {
      return;
    }

    setState(() {
      startDate = pickedDate;

      if (endDate.isBefore(
        startDate,
      )) {
        endDate = startDate;
      }
    });
  }

  Future<void> _pickEndDate() async {
    final pickedDate =
        await showDatePicker(
      context: context,
      initialDate: endDate,
      firstDate: startDate,
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data:
              Theme.of(context).copyWith(
            colorScheme:
                Theme.of(context)
                    .colorScheme
                    .copyWith(
                      primary:
                          AppColors.primary,
                      onPrimary:
                          Colors.white,
                      surface:
                          AppColors.surface,
                      onSurface:
                          AppColors.textDark,
                    ),
            datePickerTheme:
                DatePickerThemeData(
              backgroundColor:
                  AppColors.surface,
              shape:
                  RoundedRectangleBorder(
                borderRadius:
                    BorderRadius.circular(
                  18,
                ),
              ),
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedDate == null ||
        !mounted) {
      return;
    }

    setState(() {
      endDate = pickedDate;
    });
  }

  Future<void> _submitRequest() async {
    if (_isSubmitting) {
      return;
    }

    final reason =
        reasonController.text.trim();

    if (reason.isEmpty) {
      _showMessage(
        'Please enter a reason.',
      );
      return;
    }

    if (endDate.isBefore(startDate)) {
      _showMessage(
        'End date cannot be earlier than start date.',
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      final createdRequest =
          await _repository.submitRequest(
        requestType:
            selectedRequestType,
        startDate: startDate,
        endDate: endDate,
        reason: reason,
      );

      if (
        selectedAttachmentPath != null &&
        selectedAttachmentPath!.isNotEmpty
      ) {
        await _repository.uploadAttachment(
          requestId:
              createdRequest.id,
          filePath:
              selectedAttachmentPath!,
        );
      }

      if (!mounted) return;

      reasonController.clear();

      setState(() {
        selectedAttachmentName = null;
        selectedAttachmentPath = null;
        selectedTab =
            'Request History';
      });

      _showMessage(
        '$selectedRequestType submitted successfully.',
      );

      await _loadRequestData();
    } catch (error) {
      if (!mounted) return;

      _showMessage(
        error
            .toString()
            .replaceFirst(
              'Exception: ',
              '',
            ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  void _showMessage(
    String message,
  ) {
    ScaffoldMessenger.of(context)
        .showSnackBar(
      SnackBar(
        content: Text(message),
        behavior:
            SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final requestTypes =
        _repository.getRequestTypes();

    if (_isLoading) {
      return const Center(
        child:
            CircularProgressIndicator(),
      );
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding:
              const EdgeInsets.all(24),
          child: Column(
            mainAxisSize:
                MainAxisSize.min,
            children: [
              const Icon(
                Icons
                    .error_outline_rounded,
                size: 48,
                color:
                    AppColors.statusRejected,
              ),
              const SizedBox(
                height: 12,
              ),
              Text(
                _error!,
                textAlign:
                    TextAlign.center,
              ),
              const SizedBox(
                height: 16,
              ),
              FilledButton.icon(
                onPressed:
                    _loadRequestData,
                icon: const Icon(
                  Icons.refresh_rounded,
                ),
                label:
                    const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    final summary = _summary!;

    return RefreshIndicator(
      onRefresh: _loadRequestData,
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

            const SizedBox(
              height: 22,
            ),

            _EmployeeInfoCard(
              employeeName:
                  summary.employeeName,
              employeeId:
                  summary.employeeId,
              jobPosition:
                  summary.jobPosition,
              status:
                  summary.status,
            ),

            const SizedBox(
              height: 12,
            ),

            _RequestSummaryCard(
              pendingRequests:
                  summary.pendingRequests,
              approvedThisMonth:
                  summary.approvedThisMonth,
              availableLeave:
                  summary.availableLeave,
            ),

            const SizedBox(
              height: 12,
            ),

            _RequestFormCard(
              selectedTab:
                  selectedTab,

              selectedRequestType:
                  selectedRequestType,

              requestTypes:
                  requestTypes,

              startDate:
                  _formatDate(
                startDate,
              ),

              endDate:
                  _formatDate(
                endDate,
              ),

              reasonController:
                  reasonController,

              requestHistory:
                  _requestHistory,

              selectedAttachmentName:
                  selectedAttachmentName,

              isSubmitting:
                  _isSubmitting,

              onTabChanged:
                  (value) {
                setState(() {
                  selectedTab =
                      value;
                });
              },

              onRequestTypeChanged:
                  (value) {
                setState(() {
                  selectedRequestType =
                      value;
                });
              },

              onStartDateTap:
                  _pickStartDate,

              onEndDateTap:
                  _pickEndDate,

              onAttachmentTap:
                  _pickAttachment,

              onRemoveAttachment:
                  _removeAttachment,

              onSubmit:
                  _submitRequest,
            ),
          ],
        ),
      ),
    );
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
            'Request',
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w900,
              color: AppColors.textDark,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Submit and track your HR requests',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textSoft,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmployeeInfoCard extends StatelessWidget {
  final String employeeName;
  final String employeeId;
  final String jobPosition;
  final String status;

  const _EmployeeInfoCard({
    required this.employeeName,
    required this.employeeId,
    required this.jobPosition,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _InfoText(
                  label: 'Employee Name',
                  value: employeeName,
                ),
              ),
              Expanded(
                child: _InfoText(
                  label: 'Employee ID',
                  value: employeeId,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: _InfoText(
                  label: 'Job Position',
                  value: jobPosition,
                ),
              ),
              Expanded(
                child: _InfoText(
                  label: 'Status',
                  value: status,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoText extends StatelessWidget {
  final String label;
  final String value;

  const _InfoText({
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
            fontSize: 12,
            color: AppColors.textSoft,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          value,
          style: const TextStyle(
            fontSize: 15,
            color: AppColors.textDark,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }
}

class _RequestSummaryCard extends StatelessWidget {
  final int pendingRequests;
  final int approvedThisMonth;
  final int? availableLeave;

  const _RequestSummaryCard({
    required this.pendingRequests,
    required this.approvedThisMonth,
    required this.availableLeave,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 18,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _SummaryItem(
              value: pendingRequests.toString(),
              label: 'Pending',
              color: AppColors.statusPending,
            ),
          ),
          _VerticalDivider(),
          Expanded(
            child: _SummaryItem(
              value: approvedThisMonth.toString(),
              label: 'Approved',
              color: AppColors.statusApproved,
            ),
          ),
          _VerticalDivider(),
          Expanded(
            child: _SummaryItem(
              value: availableLeave?.toString() ?? '-',
              label: 'Leave Left',
              color: AppColors.statusLeave,
            ),
          ),
        ],
      ),
    );
  }
}

class _VerticalDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 42,
      color: AppColors.border,
    );
  }
}

class _SummaryItem extends StatelessWidget {
  final String value;
  final String label;
  final Color color;

  const _SummaryItem({
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 19,
            color: color,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.textSoft,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _RequestFormCard extends StatelessWidget {
  final String selectedTab;
  final String selectedRequestType;
  final List<String> requestTypes;
  final String startDate;
  final String endDate;
  final TextEditingController reasonController;
  final List<RequestHistoryModel> requestHistory;
  final ValueChanged<String> onTabChanged;
  final ValueChanged<String> onRequestTypeChanged;
  final VoidCallback onStartDateTap;
  final VoidCallback onEndDateTap;
  final VoidCallback onSubmit;
  final String? selectedAttachmentName;
  final VoidCallback onAttachmentTap;
  final VoidCallback onRemoveAttachment;
  final bool isSubmitting;

  const _RequestFormCard({
    required this.selectedTab,
    required this.selectedRequestType,
    required this.requestTypes,
    required this.startDate,
    required this.endDate,
    required this.reasonController,
    required this.requestHistory,
    required this.onTabChanged,
    required this.onRequestTypeChanged,
    required this.onStartDateTap,
    required this.onEndDateTap,
    required this.onSubmit,
    required this.selectedAttachmentName,
    required this.onAttachmentTap,
    required this.onRemoveAttachment,
    required this.isSubmitting,
  });

  @override
  Widget build(BuildContext context) {
    final bool isRequestTab = selectedTab == 'New Request';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              _TabButton(
                label: 'New Request',
                isActive: selectedTab == 'New Request',
                onTap: () => onTabChanged('New Request'),
              ),
              const SizedBox(width: 22),
              _TabButton(
                label: 'Request History',
                isActive: selectedTab == 'Request History',
                onTap: () => onTabChanged('Request History'),
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (isRequestTab)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _FormLabel(label: 'Request Type'),
                const SizedBox(height: 10),
                _RequestTypeDropdown(
                  selectedValue: selectedRequestType,
                  requestTypes: requestTypes,
                  onChanged: onRequestTypeChanged,
                ),
                const SizedBox(height: 18),

                const _FormLabel(label: 'Request Date'),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _DateBox(
                        date: startDate,
                        onTap: onStartDateTap,
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 10),
                      child: Text(
                        'to',
                        style: TextStyle(
                          color: AppColors.textSoft,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Expanded(
                      child: _DateBox(
                        date: endDate,
                        onTap: onEndDateTap,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                const _FormLabel(label: 'Reason'),
                const SizedBox(height: 10),
                TextField(
                  controller: reasonController,
                  maxLines: 5,
                  decoration: InputDecoration(
                    hintText: 'Write your request reason here...',
                    hintStyle: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 13,
                    ),
                    filled: true,
                    fillColor: AppColors.background,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                _AttachmentPlaceholder(
                  selectedAttachmentName: selectedAttachmentName,
                  onTap: onAttachmentTap,
                  onRemove: onRemoveAttachment,
                ),
                const SizedBox(height: 18),

                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton.icon(
                    onPressed: isSubmitting ? null : onSubmit,
                    icon: isSubmitting
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.send_rounded),
                    label: Text(
                      isSubmitting ? 'Submitting...' : 'Submit Request',
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
              ],
            )
          else
            _RequestHistoryList(
              items: requestHistory,
            ),
        ],
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _TabButton({
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w900,
              color: isActive ? AppColors.primaryDark : AppColors.textSoft,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            width: 42,
            height: 2,
            decoration: BoxDecoration(
              color: isActive ? AppColors.primaryDark : Colors.transparent,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ],
      ),
    );
  }
}

class _FormLabel extends StatelessWidget {
  final String label;

  const _FormLabel({
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: const TextStyle(
        fontSize: 13,
        color: AppColors.textDark,
        fontWeight: FontWeight.w900,
      ),
    );
  }
}

class _DateBox extends StatelessWidget {
  final String date;
  final VoidCallback onTap;

  const _DateBox({
    required this.date,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.background,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              const Icon(
                Icons.calendar_month_rounded,
                size: 18,
                color: AppColors.textDark,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  date,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textDark,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RequestTypeDropdown extends StatelessWidget {
  final String selectedValue;
  final List<String> requestTypes;
  final ValueChanged<String> onChanged;

  const _RequestTypeDropdown({
    required this.selectedValue,
    required this.requestTypes,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      initialValue: selectedValue,
      items: requestTypes.map((type) {
        return DropdownMenuItem<String>(
          value: type,
          child: Text(type),
        );
      }).toList(),
      onChanged: (value) {
        if (value != null) {
          onChanged(value);
        }
      },
      decoration: InputDecoration(
        filled: true,
        fillColor: AppColors.background,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
      icon: const Icon(Icons.keyboard_arrow_down_rounded),
      style: const TextStyle(
        color: AppColors.textDark,
        fontSize: 14,
        fontWeight: FontWeight.w800,
      ),
    );
  }
}

class _AttachmentPlaceholder extends StatelessWidget {
  final String? selectedAttachmentName;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  const _AttachmentPlaceholder({
    required this.selectedAttachmentName,
    required this.onTap,
    required this.onRemove,
  });

  bool get hasAttachment {
    return selectedAttachmentName != null &&
        selectedAttachmentName!.trim().isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.background,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: hasAttachment
                  ? AppColors.primary.withValues(alpha: 0.45)
                  : AppColors.border,
            ),
          ),
          child: Row(
            children: [
              Icon(
                hasAttachment
                    ? Icons.insert_drive_file_rounded
                    : Icons.attach_file_rounded,
                color: hasAttachment
                    ? AppColors.primaryDark
                    : AppColors.textSoft,
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  hasAttachment
                      ? selectedAttachmentName!
                      : 'Attachment optional',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: hasAttachment
                        ? AppColors.textDark
                        : AppColors.textSoft,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (hasAttachment)
                InkWell(
                  borderRadius: BorderRadius.circular(999),
                  onTap: onRemove,
                  child: const Padding(
                    padding: EdgeInsets.all(4),
                    child: Icon(
                      Icons.close_rounded,
                      color: AppColors.statusRejected,
                      size: 18,
                    ),
                  ),
                )
              else
                const Text(
                  'Add file',
                  style: TextStyle(
                    color: AppColors.primaryDark,
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RequestHistoryList extends StatelessWidget {
  final List<RequestHistoryModel> items;

  const _RequestHistoryList({
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(
          vertical: 32,
        ),
        child: Column(
          children: [
            Icon(
              Icons.inbox_outlined,
              size: 42,
              color: AppColors.textMuted,
            ),
            SizedBox(
              height: 10,
            ),
            Text(
              'No requests yet',
              style: TextStyle(
                color: AppColors.textSoft,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: items.map((item) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _HistoryMiniCard(item: item),
        );
      }).toList(),
    );
  }
}

class _HistoryMiniCard extends StatelessWidget {
  final RequestHistoryModel item;

  const _HistoryMiniCard({
    required this.item,
  });

  IconData _iconForType(String type) {
    switch (type.toLowerCase()) {
      case 'annual leave':
        return Icons.beach_access_rounded;
      case 'sick leave':
        return Icons.local_hospital_rounded;
      case 'permission':
        return Icons.assignment_turned_in_rounded;
      case 'business trip':
        return Icons.business_center_rounded;
      case 'attendance correction':
        return Icons.edit_calendar_rounded;
      case 'shift swap':
        return Icons.swap_horiz_rounded;
      case 'overtime':
        return Icons.more_time_rounded;
      default:
        return Icons.assignment_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = AppColors.statusColor(item.status);
    final softColor = AppColors.statusSoftColor(item.status);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: softColor,
            child: Icon(
              _iconForType(item.title),
              color: color,
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textDark,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item.dateRange,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSoft,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item.description,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textMuted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: softColor,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              item.status,
              style: TextStyle(
                fontSize: 11,
                color: color,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }
}