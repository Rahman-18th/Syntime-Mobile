import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../data/models/notification_model.dart';
import '../../data/repositories/notification_repository.dart';

class NotificationPage extends StatefulWidget {
  const NotificationPage({super.key});

  @override
  State<NotificationPage> createState() =>
      _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage> {
  final NotificationRepository _repository =
  const NotificationRepository();

  List<NotificationModel> _notifications = [];

  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();

    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final notifications =
      await _repository.getNotifications();

      if (!mounted) return;

      setState(() {
        _notifications = notifications;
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

  Future<void> _markAsRead(
      NotificationModel item,
      ) async {
    if (!item.isUnread) {
      return;
    }

    try {
      await _repository.markAsRead(
        item.id,
      );

      if (!mounted) return;

      await _loadNotifications();
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error
                .toString()
                .replaceFirst(
              'Exception: ',
              '',
            ),
          ),
          behavior:
          SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final unreadCount =
        _notifications
            .where(
              (item) => item.isUnread,
        )
            .length;

    return Scaffold(
      backgroundColor:
      AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh:
          _loadNotifications,
          child:
          _buildContent(
            unreadCount,
          ),
        ),
      ),
    );
  }

  Widget _buildContent(
      int unreadCount,
      ) {
    if (_isLoading) {
      return const CustomScrollView(
        physics:
        AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverFillRemaining(
            child: Center(
              child:
              CircularProgressIndicator(),
            ),
          ),
        ],
      );
    }

    if (_error != null) {
      return CustomScrollView(
        physics:
        const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverFillRemaining(
            child: Center(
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
                      color: AppColors
                          .statusRejected,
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
                      _loadNotifications,
                      icon: const Icon(
                        Icons
                            .refresh_rounded,
                      ),
                      label:
                      const Text(
                        'Retry',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      );
    }

    return ListView(
      physics:
      const AlwaysScrollableScrollPhysics(),
      padding:
      const EdgeInsets.fromLTRB(
        12,
        16,
        12,
        32,
      ),
      children: [
        _PageHeader(
          title: 'Notifications',
          subtitle:
          '$unreadCount unread notifications',
        ),

        const SizedBox(
          height: 22,
        ),

        if (_notifications.isEmpty)
          const _EmptyNotificationState()
        else
          ..._notifications.map(
                (item) => Padding(
              padding:
              const EdgeInsets.only(
                bottom: 8,
              ),
              child: _NotificationCard(
                item: item,
                onTap: () =>
                    _markAsRead(
                      item,
                    ),
              ),
            ),
          ),
      ],
    );
  }
}

class _PageHeader extends StatelessWidget {
  final String title;
  final String subtitle;

  const _PageHeader({
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment:
      CrossAxisAlignment.center,
      children: [
        InkWell(
          borderRadius:
          BorderRadius.circular(999),
          onTap: () =>
              Navigator.of(context).pop(),
          child: const Padding(
            padding:
            EdgeInsets.all(8),
            child: Icon(
              Icons.arrow_back_rounded,
              color:
              AppColors.textDark,
              size: 26,
            ),
          ),
        ),

        const SizedBox(
          width: 14,
        ),

        Expanded(
          child: Column(
            crossAxisAlignment:
            CrossAxisAlignment.start,
            mainAxisAlignment:
            MainAxisAlignment.center,
            children: [
              Text(
                title,
                style:
                const TextStyle(
                  color:
                  AppColors.textDark,
                  fontSize: 22,
                  fontWeight:
                  FontWeight.w900,
                  letterSpacing:
                  -0.3,
                ),
              ),

              const SizedBox(
                height: 4,
              ),

              Text(
                subtitle,
                style:
                const TextStyle(
                  color:
                  AppColors.textSoft,
                  fontSize: 12,
                  fontWeight:
                  FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _NotificationCard
    extends StatelessWidget {
  final NotificationModel item;
  final VoidCallback onTap;

  const _NotificationCard({
    required this.item,
    required this.onTap,
  });

  Color get _color {
    switch (
    item.type.toLowerCase()) {
      case 'request':
        return AppColors
            .statusApproved;

      case 'attendance':
        return AppColors.statusLate;

      case 'payroll':
        return AppColors
            .statusLeave;

      case 'schedule':
        return AppColors
            .primaryDark;

      case 'announcement':
        return AppColors.neutral;

      default:
        return AppColors
            .primaryDark;
    }
  }

  IconData get _icon {
    switch (
    item.type.toLowerCase()) {
      case 'request':
        return Icons
            .assignment_turned_in_rounded;

      case 'attendance':
        return Icons
            .access_time_filled_rounded;

      case 'payroll':
        return Icons
            .payments_rounded;

      case 'schedule':
        return Icons
            .work_history_rounded;

      case 'announcement':
        return Icons
            .campaign_rounded;

      default:
        return Icons
            .notifications_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _color;

    return Material(
      color:
      Colors.transparent,
      child: InkWell(
        borderRadius:
        BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding:
          const EdgeInsets.all(
            14,
          ),
          decoration:
          BoxDecoration(
            color:
            AppColors.surface,
            borderRadius:
            BorderRadius.circular(
              18,
            ),
            border: Border.all(
              color:
              item.isUnread
                  ? color.withValues(
                alpha: 0.25,
              )
                  : AppColors
                  .border,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black
                    .withValues(
                  alpha: 0.035,
                ),
                blurRadius: 16,
                offset:
                const Offset(
                  0,
                  8,
                ),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment:
            CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor:
                color.withValues(
                  alpha: 0.12,
                ),
                child: Icon(
                  _icon,
                  color: color,
                  size: 21,
                ),
              ),

              const SizedBox(
                width: 13,
              ),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment
                      .start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.title,
                            style:
                            const TextStyle(
                              color:
                              AppColors
                                  .textDark,
                              fontSize:
                              14,
                              fontWeight:
                              FontWeight
                                  .w900,
                            ),
                          ),
                        ),

                        if (item
                            .isUnread)
                          Container(
                            width: 8,
                            height: 8,
                            decoration:
                            BoxDecoration(
                              color:
                              color,
                              shape:
                              BoxShape
                                  .circle,
                            ),
                          ),
                      ],
                    ),

                    const SizedBox(
                      height: 5,
                    ),

                    Text(
                      item.message,
                      style:
                      const TextStyle(
                        color:
                        AppColors
                            .textSoft,
                        fontSize: 12,
                        height: 1.45,
                        fontWeight:
                        FontWeight
                            .w600,
                      ),
                    ),

                    const SizedBox(
                      height: 10,
                    ),

                    Row(
                      children: [
                        Container(
                          padding:
                          const EdgeInsets
                              .symmetric(
                            horizontal:
                            9,
                            vertical:
                            5,
                          ),
                          decoration:
                          BoxDecoration(
                            color:
                            color
                                .withValues(
                              alpha:
                              0.10,
                            ),
                            borderRadius:
                            BorderRadius
                                .circular(
                              999,
                            ),
                          ),
                          child: Text(
                            item.type,
                            style:
                            TextStyle(
                              color:
                              color,
                              fontSize:
                              10,
                              fontWeight:
                              FontWeight
                                  .w900,
                            ),
                          ),
                        ),

                        const Spacer(),

                        Text(
                          item.time,
                          style:
                          const TextStyle(
                            color:
                            AppColors
                                .textMuted,
                            fontSize:
                            11,
                            fontWeight:
                            FontWeight
                                .w700,
                          ),
                        ),
                      ],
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

class _EmptyNotificationState
    extends StatelessWidget {
  const _EmptyNotificationState();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding:
      EdgeInsets.symmetric(
        vertical: 56,
      ),
      child: Column(
        children: [
          Icon(
            Icons
                .notifications_none_rounded,
            size: 48,
            color:
            AppColors.textMuted,
          ),

          SizedBox(
            height: 12,
          ),

          Text(
            'No notifications yet',
            style:
            TextStyle(
              color:
              AppColors.textSoft,
              fontSize: 14,
              fontWeight:
              FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}