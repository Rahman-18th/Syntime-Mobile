import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../../../../core/theme/app_design_system.dart';
import '../../../../shared/widgets/app_design_widgets.dart';
import '../../data/models/request_history_model.dart';

class _RequestTypeStyle {
  final PhosphorDuotoneIconData icon;
  final Color color;
  final Color softColor;

  const _RequestTypeStyle({
    required this.icon,
    required this.color,
    required this.softColor,
  });
}

_RequestTypeStyle _styleForRequestType(String type) {
  switch (type.trim().toLowerCase()) {
    case 'annual leave':
    case 'leave':
      return const _RequestTypeStyle(
        icon: PhosphorIconsDuotone.calendarBlank,
        color: AppColors.statusLeave,
        softColor: AppColors.statusLeaveSoft,
      );
    case 'sick leave':
      return const _RequestTypeStyle(
        icon: PhosphorIconsDuotone.firstAidKit,
        color: AppColors.danger,
        softColor: AppColors.dangerSoft,
      );
    case 'permission':
      return const _RequestTypeStyle(
        icon: PhosphorIconsDuotone.fileText,
        color: AppColors.statusLeave,
        softColor: AppColors.statusLeaveSoft,
      );
    case 'business trip':
      return const _RequestTypeStyle(
        icon: PhosphorIconsDuotone.briefcase,
        color: AppColors.primaryDark,
        softColor: AppColors.primaryLight,
      );
    case 'attendance correction':
      return const _RequestTypeStyle(
        icon: PhosphorIconsDuotone.clockClockwise,
        color: AppColors.statusLate,
        softColor: AppColors.statusLateSoft,
      );
    case 'shift swap':
      return const _RequestTypeStyle(
        icon: PhosphorIconsDuotone.arrowsLeftRight,
        color: AppColors.primaryDark,
        softColor: AppColors.primaryLight,
      );
    case 'overtime':
      return const _RequestTypeStyle(
        icon: PhosphorIconsDuotone.lightning,
        color: AppColors.purple,
        softColor: AppColors.purpleSoft,
      );
    default:
      return const _RequestTypeStyle(
        icon: PhosphorIconsDuotone.paperPlaneTilt,
        color: AppColors.primaryDark,
        softColor: AppColors.primaryLight,
      );
  }
}

class RequestPageTitle extends StatelessWidget {
  const RequestPageTitle({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const IconChip(
          icon: PhosphorIconsDuotone.paperPlaneTilt,
          color: AppColors.info,
          backgroundColor: AppColors.infoSoft,
          size: 44,
          iconSize: 22,
          borderRadius: 15,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'HR Requests',
                style: AppTypography.titleLarge(),
              ),
              const SizedBox(height: 2),
              Text(
                'Submit leave, permission, and corrections',
                style: AppTypography.caption(),
              ),
            ],
          ),
        ),
      ],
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
    return AppCard(
      padding: const EdgeInsets.all(14),
      borderRadius: 18,
      child: Row(
        children: [
          const IconChip(
            icon: PhosphorIconsDuotone.identificationBadge,
            size: 44,
            iconSize: 22,
            borderRadius: 14,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  employeeName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.titleMedium().copyWith(fontSize: 15),
                ),
                const SizedBox(height: 3),
                Text(
                  '$jobPosition • ID $employeeId',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.caption().copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          StatusChip(
            label: status,
            icon: PhosphorIconsDuotone.shieldCheck,
            color: AppColors.primaryDark,
            backgroundColor: AppColors.primaryLight,
          ),
        ],
      ),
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
    final leaveValue = (availableLeave ?? 0).toString();

    return Row(
      children: [
        Expanded(
          child: StatTile(
            icon: PhosphorIconsDuotone.hourglassHigh,
            value: pendingRequests.toString(),
            label: 'Pending',
            color: AppColors.statusPending,
            softColor: AppColors.statusPendingSoft,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: StatTile(
            icon: PhosphorIconsDuotone.checkCircle,
            value: approvedThisMonth.toString(),
            label: 'Approved',
            color: AppColors.statusApproved,
            softColor: AppColors.statusApprovedSoft,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: StatTile(
            icon: PhosphorIconsDuotone.calendarBlank,
            value: leaveValue,
            label: 'Leave Left',
            color: AppColors.statusLeave,
            softColor: AppColors.statusLeaveSoft,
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

    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: AppColors.surfaceAlt,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _TabButton(
                    icon: PhosphorIconsDuotone.plusCircle,
                    label: 'New Request',
                    isActive: selectedTab == 'New Request',
                    onTap: () => onTabChanged('New Request'),
                  ),
                ),
                Expanded(
                  child: _TabButton(
                    icon: PhosphorIconsDuotone.clockCounterClockwise,
                    label: 'History (${requestHistory.length})',
                    isActive: selectedTab == 'Request History',
                    onTap: () => onTabChanged('Request History'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          if (isRequestTab)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _FormLabel(
                  icon: PhosphorIconsDuotone.listBullets,
                  label: 'Request Type',
                ),
                const SizedBox(height: 8),
                _RequestTypeDropdown(
                  selectedValue: selectedRequestType,
                  requestTypes: requestTypes,
                  onChanged: onRequestTypeChanged,
                ),
                const SizedBox(height: 16),
                const _FormLabel(
                  icon: PhosphorIconsDuotone.calendarDots,
                  label: 'Request Date',
                ),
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
                      child: PhosphorIcon(
                        PhosphorIconsDuotone.arrowRight,
                        size: 16,
                        color: AppColors.textMuted,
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
                const _FormLabel(
                  icon: PhosphorIconsDuotone.notePencil,
                  label: 'Reason',
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: reasonController,
                  maxLines: 4,
                  style: AppTypography.body(),
                  decoration: InputDecoration(
                    hintText: 'Write your request reason here...',
                    hintStyle: AppTypography.caption(
                      color: AppColors.textMuted,
                    ).copyWith(fontSize: 13, fontWeight: FontWeight.w500),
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
                        width: 1.5,
                      ),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const _FormLabel(
                  icon: PhosphorIconsDuotone.paperclip,
                  label: 'Supporting Document',
                ),
                const SizedBox(height: 8),
                _AttachmentPlaceholder(
                  selectedAttachmentName: selectedAttachmentName,
                  onTap: onAttachmentTap,
                  onRemove: onRemoveAttachment,
                ),
                const SizedBox(height: 20),
                PrimaryButton(
                  label: isSubmitting ? 'Submitting...' : 'Submit Request',
                  icon: PhosphorIconsDuotone.paperPlaneTilt,
                  isLoading: isSubmitting,
                  onPressed: isSubmitting ? null : onSubmit,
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
  final PhosphorDuotoneIconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _TabButton({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(11),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        constraints: const BoxConstraints(minHeight: 44),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isActive ? AppColors.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(11),
          boxShadow: isActive ? AppShadows.card : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            PhosphorIcon(
              icon,
              size: 16,
              color: isActive ? AppColors.primaryDark : AppColors.textSoft,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.caption(
                  color: isActive ? AppColors.primaryDark : AppColors.textSoft,
                ).copyWith(
                  fontWeight: isActive ? FontWeight.w800 : FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FormLabel extends StatelessWidget {
  final PhosphorDuotoneIconData icon;
  final String label;

  const _FormLabel({
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        PhosphorIcon(icon, size: 15, color: AppColors.primaryDark),
        const SizedBox(width: 6),
        Text(
          label,
          style: AppTypography.caption(color: AppColors.textDark).copyWith(
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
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
              const PhosphorIcon(
                PhosphorIconsDuotone.calendarBlank,
                size: 17,
                color: AppColors.primaryDark,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  date,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.tabular(
                    size: 13,
                    weight: FontWeight.w700,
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
        final style = _styleForRequestType(type);
        return DropdownMenuItem<String>(
          value: type,
          child: Row(
            children: [
              PhosphorIcon(
                style.icon,
                size: 18,
                color: style.color,
              ),
              const SizedBox(width: 10),
              Text(type),
            ],
          ),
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
            width: 1.5,
          ),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
      icon: const PhosphorIcon(
        PhosphorIconsDuotone.caretDown,
        size: 18,
        color: AppColors.textSoft,
      ),
      style: AppTypography.bodyBold(),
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

  PhosphorDuotoneIconData get _fileIcon {
    final name = selectedAttachmentName?.toLowerCase() ?? '';
    if (name.endsWith('.pdf')) return PhosphorIconsDuotone.filePdf;
    if (name.endsWith('.jpg') ||
        name.endsWith('.jpeg') ||
        name.endsWith('.png')) {
      return PhosphorIconsDuotone.image;
    }
    return PhosphorIconsDuotone.fileText;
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
          constraints: const BoxConstraints(minHeight: 48),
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
              PhosphorIcon(
                hasAttachment ? _fileIcon : PhosphorIconsDuotone.cloudArrowUp,
                color: hasAttachment ? AppColors.primaryDark : AppColors.textSoft,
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
                  style: AppTypography.caption(
                    color:
                        hasAttachment ? AppColors.textDark : AppColors.textSoft,
                  ).copyWith(fontSize: 13),
                ),
              ),
              if (hasAttachment)
                InkWell(
                  borderRadius: BorderRadius.circular(999),
                  onTap: onRemove,
                  child: const Padding(
                    padding: EdgeInsets.all(4),
                    child: PhosphorIcon(
                      PhosphorIconsDuotone.xCircle,
                      color: AppColors.danger,
                      size: 19,
                    ),
                  ),
                )
              else
                Text(
                  'Add file',
                  style: AppTypography.caption(color: AppColors.primaryDark)
                      .copyWith(fontWeight: FontWeight.w700),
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
        padding: EdgeInsets.symmetric(vertical: 16),
        child: EmptyState(
          icon: PhosphorIconsDuotone.tray,
          title: 'No requests yet',
          subtitle: 'Submitted leave and permission requests will appear here.',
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

  @override
  Widget build(BuildContext context) {
    final typeStyle = _styleForRequestType(item.title);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceAlt,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          IconChip(
            icon: typeStyle.icon,
            color: typeStyle.color,
            backgroundColor: typeStyle.softColor,
            size: 40,
            iconSize: 20,
            borderRadius: 12,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodyBold(),
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    const PhosphorIcon(
                      PhosphorIconsDuotone.calendarBlank,
                      size: 12,
                      color: AppColors.textMuted,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        item.dateRange,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.caption().copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
                if (item.description.trim().isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    item.description,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.caption(color: AppColors.textMuted)
                        .copyWith(fontSize: 11, fontWeight: FontWeight.w500),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          StatusChip.forStatus(item.status),
        ],
      ),
    );
  }
}
