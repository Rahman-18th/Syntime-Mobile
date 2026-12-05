import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_design_system.dart';
import '../../../../shared/widgets/app_design_widgets.dart';
import '../widgets/profile_setting_widgets.dart';

class NotificationSettingsPage extends StatefulWidget {
  const NotificationSettingsPage({super.key});

  @override
  State<NotificationSettingsPage> createState() =>
      _NotificationSettingsPageState();
}

class _NotificationSettingsPageState extends State<NotificationSettingsPage> {
  static const String _keyClockInReminder = 'notif_clock_in_reminder';
  static const String _keyClockOutReminder = 'notif_clock_out_reminder';
  static const String _keyRequestApproval = 'notif_request_approval';
  static const String _keyPayslipNotification = 'notif_payslip_notification';

  bool clockInReminder = true;
  bool clockOutReminder = true;
  bool requestApproval = true;
  bool payslipNotification = false;
  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!mounted) return;
      setState(() {
        clockInReminder = prefs.getBool(_keyClockInReminder) ?? true;
        clockOutReminder = prefs.getBool(_keyClockOutReminder) ?? true;
        requestApproval = prefs.getBool(_keyRequestApproval) ?? true;
        payslipNotification = prefs.getBool(_keyPayslipNotification) ?? false;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  Future<void> _saveSettings({bool showFeedback = true}) async {
    if (_isSaving) return;
    setState(() => _isSaving = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyClockInReminder, clockInReminder);
      await prefs.setBool(_keyClockOutReminder, clockOutReminder);
      await prefs.setBool(_keyRequestApproval, requestApproval);
      await prefs.setBool(_keyPayslipNotification, payslipNotification);
      if (!mounted) return;
      if (showFeedback) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppL10n.t(context, 'notif_settings_saved')),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ProfileSettingsScaffold(
      title: AppL10n.t(context, 'notification_settings'),
      children: _isLoading
          ? const [AppPageLoadingView()]
          : [
              ProfileSectionTitle(
                title: AppL10n.t(context, 'attendance_reminder'),
                icon: PhosphorIconsDuotone.clock,
              ),
              ProfileSectionCard(
                children: [
                  _SwitchSettingTile(
                    icon: PhosphorIconsDuotone.signIn,
                    color: AppColors.primaryDark,
                    softColor: AppColors.primaryLight,
                    title: AppL10n.t(context, 'clock_in_reminder'),
                    subtitle: AppL10n.t(context, 'clock_in_reminder_sub'),
                    value: clockInReminder,
                    onChanged: (value) {
                      setState(() => clockInReminder = value);
                      _saveSettings(showFeedback: false);
                    },
                  ),
                  const Divider(height: 1),
                  _SwitchSettingTile(
                    icon: PhosphorIconsDuotone.signOut,
                    color: AppColors.statusLate,
                    softColor: AppColors.statusLateSoft,
                    title: AppL10n.t(context, 'clock_out_reminder'),
                    subtitle: AppL10n.t(context, 'clock_out_reminder_sub'),
                    value: clockOutReminder,
                    onChanged: (value) {
                      setState(() => clockOutReminder = value);
                      _saveSettings(showFeedback: false);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 18),
              ProfileSectionTitle(
                title: AppL10n.t(context, 'app_notification'),
                icon: PhosphorIconsDuotone.bellRinging,
              ),
              ProfileSectionCard(
                children: [
                  _SwitchSettingTile(
                    icon: PhosphorIconsDuotone.checkCircle,
                    color: AppColors.info,
                    softColor: AppColors.infoSoft,
                    title: AppL10n.t(context, 'request_approval'),
                    subtitle: AppL10n.t(context, 'request_approval_sub'),
                    value: requestApproval,
                    onChanged: (value) {
                      setState(() => requestApproval = value);
                      _saveSettings(showFeedback: false);
                    },
                  ),
                  const Divider(height: 1),
                  _SwitchSettingTile(
                    icon: PhosphorIconsDuotone.receipt,
                    color: AppColors.purple,
                    softColor: AppColors.purpleSoft,
                    title: AppL10n.t(context, 'payslip_notif'),
                    subtitle: AppL10n.t(context, 'payslip_notif_sub'),
                    value: payslipNotification,
                    onChanged: (value) {
                      setState(() => payslipNotification = value);
                      _saveSettings(showFeedback: false);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 20),
              ProfilePrimaryButton(
                label: AppL10n.t(context, 'save_notif_settings'),
                icon: PhosphorIconsDuotone.floppyDisk,
                onTap: () => _saveSettings(showFeedback: true),
              ),
            ],
    );
  }
}

class _SwitchSettingTile extends StatelessWidget {
  final PhosphorDuotoneIconData icon;
  final Color color;
  final Color softColor;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SwitchSettingTile({
    required this.icon,
    required this.color,
    required this.softColor,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          IconChip(
            icon: icon,
            color: color,
            backgroundColor: softColor,
            size: 40,
            iconSize: 20,
            borderRadius: 13,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.bodyBold(),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: AppTypography.caption().copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            activeThumbColor: AppColors.primary,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
