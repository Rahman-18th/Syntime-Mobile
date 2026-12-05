import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_design_system.dart';
import '../../../../shared/widgets/app_design_widgets.dart';
import '../../data/models/notification_model.dart';
import '../../data/repositories/notification_repository.dart';

class NotificationPage extends StatefulWidget {
  const NotificationPage({super.key});

  @override
  State<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage> {
  final NotificationRepository _repository = const NotificationRepository();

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
      final notifications = await _repository.getNotifications();
      if (!mounted) return;
      setState(() {
        _notifications = notifications;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  Future<void> _markAsRead(NotificationModel item) async {
    if (!item.isUnread) {
      return;
    }

    try {
      await _repository.markAsRead(item.id);
      if (!mounted) return;
      await _loadNotifications();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('Exception: ', '')),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final unreadCount = _notifications.where((item) => item.isUnread).length;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: AppMeshBackground(
        child: SafeArea(
          child: RefreshIndicator(
            color: AppColors.primary,
            onRefresh: _loadNotifications,
            child: _buildContent(unreadCount),
          ),
        ),
      ),
    );
  }

  Widget _buildContent(int unreadCount) {
    if (_isLoading) {
      return const CustomScrollView(
        physics: AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverFillRemaining(
            hasScrollBody: false,
            child: AppPageLoadingView(),
          ),
        ],
      );
    }

    if (_error != null) {
      return CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverFillRemaining(
            child: ErrorState(
              message: _error!,
              retryLabel: AppL10n.t(context, 'retry'),
              onRetry: _loadNotifications,
            ),
          ),
        ],
      );
    }

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        _PageHeader(
          title: 'Notifications',
          unreadCount: unreadCount,
        ),
        const SizedBox(height: 20),
        if (_notifications.isEmpty)
          const EmptyState(
            icon: PhosphorIconsDuotone.bellSlash,
            title: 'No notifications yet',
            subtitle:
                'Updates on attendance, requests, and payroll will appear here.',
          )
        else
          ..._notifications.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _NotificationCard(
                item: item,
                onTap: () => _markAsRead(item),
              ),
            ),
          ),
      ],
    );
  }
}

class _PageHeader extends StatelessWidget {
  final String title;
  final int unreadCount;

  const _PageHeader({
    required this.title,
    required this.unreadCount,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const AppGlassBackButton(),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTypography.titleLarge(),
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  PhosphorIcon(
                    unreadCount > 0
                        ? PhosphorIconsDuotone.bellRinging
                        : PhosphorIconsDuotone.checks,
                    size: 14,
                    color: unreadCount > 0
                        ? AppColors.primaryDark
                        : AppColors.textMuted,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    unreadCount > 0
                        ? '$unreadCount unread notifications'
                        : 'All caught up',
                    style: AppTypography.caption(),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _NotificationCard extends StatelessWidget {
  final NotificationModel item;
  final VoidCallback onTap;

  const _NotificationCard({
    required this.item,
    required this.onTap,
  });

  Color get _color {
    switch (item.type.toLowerCase()) {
      case 'request':
        return AppColors.statusLeave;
      case 'attendance':
        return AppColors.statusLate;
      case 'payroll':
        return AppColors.purple;
      case 'schedule':
        return AppColors.primaryDark;
      case 'announcement':
        return AppColors.neutral;
      default:
        return AppColors.primaryDark;
    }
  }

  Color get _softColor {
    switch (item.type.toLowerCase()) {
      case 'request':
        return AppColors.statusLeaveSoft;
      case 'attendance':
        return AppColors.statusLateSoft;
      case 'payroll':
        return AppColors.purpleSoft;
      case 'schedule':
        return AppColors.primaryLight;
      case 'announcement':
        return AppColors.neutralSoft;
      default:
        return AppColors.primaryLight;
    }
  }

  PhosphorDuotoneIconData get _icon {
    switch (item.type.toLowerCase()) {
      case 'request':
        return PhosphorIconsDuotone.paperPlaneTilt;
      case 'attendance':
        return PhosphorIconsDuotone.clock;
      case 'payroll':
        return PhosphorIconsDuotone.wallet;
      case 'schedule':
        return PhosphorIconsDuotone.calendarDots;
      case 'announcement':
        return PhosphorIconsDuotone.megaphoneSimple;
      default:
        return PhosphorIconsDuotone.bell;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _color;
    final softColor = _softColor;

    return AppCard(
      padding: const EdgeInsets.all(14),
      color: item.isUnread
          ? AppColors.surface
          : AppColors.surface.withValues(alpha: 0.90),
      borderColor:
          item.isUnread ? color.withValues(alpha: 0.35) : AppColors.border,
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconChip(
            icon: _icon,
            color: color,
            backgroundColor: softColor,
            size: 42,
            iconSize: 20,
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.title,
                        style: AppTypography.bodyBold().copyWith(
                          fontWeight: item.isUnread
                              ? FontWeight.w800
                              : FontWeight.w700,
                        ),
                      ),
                    ),
                    if (item.isUnread) ...[
                      const SizedBox(width: 8),
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  item.message,
                  style: AppTypography.caption().copyWith(
                    height: 1.45,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    StatusChip(
                      label: item.type,
                      icon: _icon,
                      color: color,
                      backgroundColor: softColor,
                    ),
                    const Spacer(),
                    const PhosphorIcon(
                      PhosphorIconsDuotone.clock,
                      size: 13,
                      color: AppColors.textMuted,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      item.time,
                      style: AppTypography.caption(
                        color: AppColors.textMuted,
                      ).copyWith(fontSize: 11),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
