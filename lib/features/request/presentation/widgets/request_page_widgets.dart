import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../shared/widgets/app_surface_card.dart';
import '../../data/models/request_history_model.dart';

class RequestPageTitle extends StatelessWidget {
  const RequestPageTitle({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        children: [
          Text(
            'Request',
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w800,
              color: AppColors.textDark,
              letterSpacing: -0.3,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'Submit and track your HR requests',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColors.textSoft,
            ),
          ),
        ],
      ),
    );
  }
}

class RequestEmployeeInfoCard extends StatelessWidget {
  final String employeeName;
  final String employeeId;
  final String jobPosition;
  final String status;

  const RequestEmployeeInfoCard({
    super.key,
    required this.employeeName,
    required this.employeeId,
    required this.jobPosition,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    return AppSurfaceCard(
      padding: const EdgeInsets.all(18),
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
          const SizedBox(height: 16),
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
            fontSize: 11,
            color: AppColors.textSoft,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            color: AppColors.textDark,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class RequestSummaryCard extends StatelessWidget {
  final int pendingRequests;
  final int approvedThisMonth;
  final int? availableLeave;

  const RequestSummaryCard({
    super.key,
    required this.pendingRequests,
    required this.approvedThisMonth,
    required this.availableLeave,
  });

  @override
  Widget build(BuildContext context) {
    return AppSurfaceCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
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
      height: 36,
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
            fontSize: 20,
            color: color,
            fontWeight: FontWeight.w800,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(height: 3),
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

class RequestFormCard extends StatelessWidget {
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

  const RequestFormCard({
    super.key,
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

    return AppSurfaceCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: AppColors.surfaceAlt,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _TabButton(
                    label: 'New Request',
                    isActive: selectedTab == 'New Request',
                    onTap: () => onTabChanged('New Request'),
                  ),
                ),
                Expanded(
                  child: _TabButton(
                    label: 'Request History',
                    isActive: selectedTab == 'Request History',
                    onTap: () => onTabChanged('Request History'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          if (isRequestTab)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _FormLabel(label: 'Request Type'),
                const SizedBox(height: 8),
                _RequestTypeDropdown(
                  selectedValue: selectedRequestType,
                  requestTypes: requestTypes,
                  onChanged: onRequestTypeChanged,
                ),
                const SizedBox(height: 16),
                const _FormLabel(label: 'Request Date'),
                const SizedBox(height: 8),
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
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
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
                const SizedBox(height: 16),
                const _FormLabel(label: 'Reason'),
                const SizedBox(height: 8),
                TextField(
                  controller: reasonController,
                  maxLines: 4,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textDark,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Write your request reason here...',
                    hintStyle: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 13,
                    ),
                    filled: true,
                    fillColor: AppColors.background,
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                        color: AppColors.primary,
                        width: 1.4,
                      ),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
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
                        : const Icon(Icons.send_rounded, size: 18),
                    label: Text(
                      isSubmitting ? 'Submitting...' : 'Submit Request',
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
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(vertical: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isActive ? AppColors.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          boxShadow: isActive ? AppShadows.card : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: isActive ? FontWeight.w700 : FontWeight.w600,
            color: isActive ? AppColors.primaryDark : AppColors.textSoft,
          ),
        ),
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
        fontWeight: FontWeight.w700,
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
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.calendar_month_rounded,
                size: 17,
                color: AppColors.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  date,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textDark,
                    fontWeight: FontWeight.w700,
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
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: AppColors.primary,
            width: 1.4,
          ),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
      icon: const Icon(Icons.keyboard_arrow_down_rounded),
      style: const TextStyle(
        color: AppColors.textDark,
        fontSize: 14,
        fontWeight: FontWeight.w700,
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
                color: hasAttachment ? AppColors.primary : AppColors.textSoft,
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  hasAttachment
                      ? selectedAttachmentName!
                      : 'Attachment optional (PDF/JPG/PNG)',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color:
                        hasAttachment ? AppColors.textDark : AppColors.textSoft,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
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
                    color: AppColors.primary,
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
        padding: EdgeInsets.symmetric(vertical: 32),
        child: Column(
          children: [
            Icon(
              Icons.inbox_outlined,
              size: 40,
              color: AppColors.textMuted,
            ),
            SizedBox(height: 10),
            Text(
              'No requests yet',
              style: TextStyle(
                color: AppColors.textSoft,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: items.map((item) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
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
        color: AppColors.surfaceAlt,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: softColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              _iconForType(item.title),
              color: color,
              size: 19,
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
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  item.dateRange,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSoft,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (item.description.trim().isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    item.description,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textMuted,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          AppStatusBadge(
            label: item.status,
            color: color,
            backgroundColor: softColor,
          ),
        ],
      ),
    );
  }
}
