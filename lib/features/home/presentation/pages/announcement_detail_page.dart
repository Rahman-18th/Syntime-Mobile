import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../../../../core/theme/app_design_system.dart';
import '../../../../shared/widgets/app_design_widgets.dart';
import '../../data/models/announcement_model.dart';

class AnnouncementDetailPage extends StatelessWidget {
  final AnnouncementModel announcement;

  const AnnouncementDetailPage({
    super.key,
    required this.announcement,
  });

  @override
  Widget build(BuildContext context) {
    final style = _announcementStyle(announcement.priority);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: AppMeshBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    AppGlassBackButton(),
                    SizedBox(width: 14),
                    Expanded(
                      child: _HeaderTitle(),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                AppCard(
                  padding: const EdgeInsets.all(20),
                  borderColor: style.color.withValues(alpha: 0.28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          IconChip(
                            icon: style.icon,
                            color: style.color,
                            backgroundColor: style.softColor,
                            size: 46,
                            iconSize: 23,
                            borderRadius: 15,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  announcement.title,
                                  style: AppTypography.titleLarge().copyWith(
                                    fontSize: 19,
                                    height: 1.25,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 10,
                                  runSpacing: 6,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    StatusChip(
                                      label:
                                          _priorityLabel(announcement.priority),
                                      icon: style.icon,
                                      color: style.color,
                                      backgroundColor: style.softColor,
                                    ),
                                    if (announcement.createdAt != null)
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const PhosphorIcon(
                                            PhosphorIconsDuotone.calendarBlank,
                                            size: 13,
                                            color: AppColors.textMuted,
                                          ),
                                          const SizedBox(width: 5),
                                          Text(
                                            _formatAnnouncementDate(
                                              announcement.createdAt!,
                                            ),
                                            style: AppTypography.caption()
                                                .copyWith(fontSize: 11),
                                          ),
                                        ],
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      const Divider(color: AppColors.border),
                      const SizedBox(height: 16),
                      Text(
                        announcement.message,
                        style: AppTypography.body().copyWith(height: 1.7),
                      ),
                    ],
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

class _HeaderTitle extends StatelessWidget {
  const _HeaderTitle();

  @override
  Widget build(BuildContext context) {
    return Text(
      'Announcement',
      style: AppTypography.titleLarge(),
    );
  }
}

class _AnnouncementStyle {
  final Color color;
  final Color softColor;
  final PhosphorDuotoneIconData icon;

  const _AnnouncementStyle({
    required this.color,
    required this.softColor,
    required this.icon,
  });
}

_AnnouncementStyle _announcementStyle(String priority) {
  switch (priority.toLowerCase()) {
    case 'urgent':
      return const _AnnouncementStyle(
        color: AppColors.statusRejected,
        softColor: AppColors.statusRejectedSoft,
        icon: PhosphorIconsDuotone.warning,
      );
    case 'important':
      return const _AnnouncementStyle(
        color: AppColors.statusLate,
        softColor: AppColors.statusLateSoft,
        icon: PhosphorIconsDuotone.warningCircle,
      );
    default:
      return const _AnnouncementStyle(
        color: AppColors.primaryDark,
        softColor: AppColors.primaryLight,
        icon: PhosphorIconsDuotone.megaphoneSimple,
      );
  }
}

String _priorityLabel(String priority) {
  switch (priority.toLowerCase()) {
    case 'urgent':
      return 'URGENT';
    case 'important':
      return 'IMPORTANT';
    default:
      return 'NORMAL';
  }
}

String _formatAnnouncementDate(DateTime date) {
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

  final localDate = date.toLocal();
  return '${localDate.day} ${months[localDate.month - 1]} ${localDate.year}';
}
