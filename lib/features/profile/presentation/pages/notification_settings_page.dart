import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../widgets/profile_setting_widgets.dart';

class NotificationSettingsPage extends StatefulWidget {
  const NotificationSettingsPage({super.key});

  @override
  State<NotificationSettingsPage> createState() =>
      _NotificationSettingsPageState();
}

class _NotificationSettingsPageState extends State<NotificationSettingsPage> {
  bool clockInReminder = true;
  bool clockOutReminder = true;
  bool requestApproval = true;
  bool payslipNotification = false;

  @override
  Widget build(BuildContext context) {
    return ProfileSettingsScaffold(
      title: 'Notification',
      children: [
        const ProfileSectionTitle(title: 'Attendance Reminder'),
        ProfileSectionCard(
          children: [
            _SwitchSettingTile(
              icon: Icons.login_rounded,
              title: 'Clock In Reminder',
              subtitle: 'Remind me before working hours',
              value: clockInReminder,
              onChanged: (value) => setState(() => clockInReminder = value),
            ),
            const Divider(height: 1),
            _SwitchSettingTile(
              icon: Icons.logout_rounded,
              title: 'Clock Out Reminder',
              subtitle: 'Remind me after working hours',
              value: clockOutReminder,
              onChanged: (value) => setState(() => clockOutReminder = value),
            ),
          ],
        ),
        const SizedBox(height: 18),
        const ProfileSectionTitle(title: 'Application Notification'),
        ProfileSectionCard(
          children: [
            _SwitchSettingTile(
              icon: Icons.task_alt_rounded,
              title: 'Request Approval',
              subtitle: 'Notify when request status changes',
              value: requestApproval,
              onChanged: (value) => setState(() => requestApproval = value),
            ),
            const Divider(height: 1),
            _SwitchSettingTile(
              icon: Icons.receipt_long_rounded,
              title: 'Payslip Notification',
              subtitle: 'Notify when payslip is available',
              value: payslipNotification,
              onChanged: (value) => setState(() => payslipNotification = value),
            ),
          ],
        ),
        const SizedBox(height: 20),
        ProfilePrimaryButton(
          label: 'Save Notification Settings',
          icon: Icons.save_outlined,
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Notification settings saved.'),
                behavior: SnackBarBehavior.floating,
              ),
            );
          },
        ),
      ],
    );
  }
}

class _SwitchSettingTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SwitchSettingTile({
    required this.icon,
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
          CircleAvatar(
            radius: 19,
            backgroundColor: AppColors.primaryLight,
            child: Icon(
              icon,
              color: AppColors.primary,
              size: 19,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textDark,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSoft,
                    fontWeight: FontWeight.w600,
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