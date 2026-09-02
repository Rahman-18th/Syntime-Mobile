import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../data/models/announcement_model.dart';

class AnnouncementDetailPage extends StatelessWidget {
  final AnnouncementModel announcement;

  const AnnouncementDetailPage({
    super.key,
    required this.announcement,
  });

  @override
  Widget build(BuildContext context) {
    final style = _announcementStyle(
      announcement.priority,
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            12,
            16,
            12,
            32,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _PageHeader(
                onBack: () {
                  Navigator.of(context).pop();
                },
              ),

              const SizedBox(height: 22),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: style.color.withValues(
                      alpha: 0.25,
                    ),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(
                        alpha: 0.035,
                      ),
                      blurRadius: 18,
                      offset: const Offset(
                        0,
                        8,
                      ),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: style.softColor,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            style.icon,
                            color: style.color,
                            size: 22,
                          ),
                        ),

                        const SizedBox(width: 12),

                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [
                              Text(
                                announcement.title,
                                style: const TextStyle(
                                  color:
                                  AppColors.textDark,
                                  fontSize: 20,
                                  fontWeight:
                                  FontWeight.w900,
                                  height: 1.25,
                                ),
                              ),

                              const SizedBox(height: 8),

                              Row(
                                children: [
                                  Container(
                                    padding:
                                    const EdgeInsets.symmetric(
                                      horizontal: 9,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: style.softColor,
                                      borderRadius:
                                      BorderRadius.circular(
                                        999,
                                      ),
                                    ),
                                    child: Text(
                                      _priorityLabel(
                                        announcement.priority,
                                      ),
                                      style: TextStyle(
                                        color: style.color,
                                        fontSize: 10,
                                        fontWeight:
                                        FontWeight.w900,
                                      ),
                                    ),
                                  ),

                                  if (announcement
                                      .createdAt !=
                                      null) ...[
                                    const SizedBox(
                                      width: 10,
                                    ),
                                    Text(
                                      _formatAnnouncementDate(
                                        announcement
                                            .createdAt!,
                                      ),
                                      style:
                                      const TextStyle(
                                        color:
                                        AppColors
                                            .textMuted,
                                        fontSize: 11,
                                        fontWeight:
                                        FontWeight
                                            .w600,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    const Divider(),

                    const SizedBox(height: 16),

                    Text(
                      announcement.message,
                      style: const TextStyle(
                        color: AppColors.textDark,
                        fontSize: 14,
                        height: 1.7,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PageHeader extends StatelessWidget {
  final VoidCallback onBack;

  const _PageHeader({
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: onBack,
          child: const Padding(
            padding: EdgeInsets.all(8),
            child: Icon(
              Icons.arrow_back_rounded,
              color: AppColors.textDark,
              size: 26,
            ),
          ),
        ),

        const SizedBox(width: 14),

        const Expanded(
          child: Text(
            'Announcement Detail',
            style: TextStyle(
              color: AppColors.textDark,
              fontSize: 21,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ],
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
  switch (priority.toLowerCase()) {
    case 'urgent':
      return _AnnouncementStyle(
        color: AppColors.statusRejected,
        softColor:
        AppColors.statusRejectedSoft,
        icon:
        Icons.warning_amber_rounded,
      );

    case 'important':
      return _AnnouncementStyle(
        color: AppColors.statusLate,
        softColor:
        AppColors.statusLateSoft,
        icon:
        Icons.priority_high_rounded,
      );

    default:
      return const _AnnouncementStyle(
        color: AppColors.primaryDark,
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
  switch (priority.toLowerCase()) {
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