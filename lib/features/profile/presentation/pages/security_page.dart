import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../widgets/profile_setting_widgets.dart';

class SecurityPage extends StatelessWidget {
  const SecurityPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ProfileSettingsScaffold(
      title: 'Security',
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: Colors.white24,
                child: Icon(
                  Icons.verified_user_outlined,
                  color: Colors.white,
                ),
              ),
              SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Account Protected',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Keep your password and account access secure.',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        const ProfileSectionTitle(title: 'Security Settings'),
        ProfileSectionCard(
          children: [
            ProfileInfoTile(
              icon: Icons.password_rounded,
              title: 'Change Password',
              value: 'Update your login password',
              trailing: const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textMuted,
              ),
              onTap: () => _showMessage(context, 'Change password opened.'),
            ),
            const Divider(height: 1),
            ProfileInfoTile(
              icon: Icons.pin_outlined,
              title: 'Security PIN',
              value: 'Set app PIN protection',
              trailing: const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textMuted,
              ),
              onTap: () => _showMessage(context, 'Security PIN opened.'),
            ),
            const Divider(height: 1),
            ProfileInfoTile(
              icon: Icons.fingerprint_rounded,
              title: 'Biometric Login',
              value: 'Fingerprint or face recognition',
              trailing: const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textMuted,
              ),
              onTap: () => _showMessage(context, 'Biometric login opened.'),
            ),
            const Divider(height: 1),
            ProfileInfoTile(
              icon: Icons.devices_other_rounded,
              title: 'Active Devices',
              value: 'Manage signed-in devices',
              trailing: const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textMuted,
              ),
              onTap: () => _showMessage(context, 'Active devices opened.'),
            ),
          ],
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: OutlinedButton.icon(
            onPressed: () =>
                _showMessage(context, 'Logout from all devices requested.'),
            icon: const Icon(Icons.logout_rounded, size: 19),
            label: const Text('Logout from All Devices'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.danger,
              side: const BorderSide(color: AppColors.danger),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              textStyle: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ),
      ],
    );
  }

  static void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}