import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_design_system.dart';
import '../../../../shared/widgets/app_design_widgets.dart';
import '../../../auth/data/repositories/auth_repository.dart';
import '../widgets/profile_setting_widgets.dart';

class SecurityPage extends StatelessWidget {
  const SecurityPage({super.key});

  // TODO: Re-enable Security PIN, Biometric Login, Active Devices, and Logout All Devices once v2 security implementation is ready.
  static const bool _enableAdvancedSecurityV2 = false;

  @override
  Widget build(BuildContext context) {
    return ProfileSettingsScaffold(
      title: AppL10n.t(context, 'security'),
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: AppColors.heroGradient,
            borderRadius: BorderRadius.circular(AppRadius.card),
            boxShadow: AppShadows.emeraldGlow,
          ),
          child: Row(
            children: [
              GlassCard(
                variant: GlassCardVariant.emeraldHero,
                borderRadius: 16,
                padding: EdgeInsets.zero,
                child: const SizedBox(
                  width: 48,
                  height: 48,
                  child: Center(
                    child: PhosphorIcon(
                      PhosphorIconsDuotone.shieldCheck,
                      color: Colors.white,
                      size: 26,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppL10n.t(context, 'account_protected'),
                      style: AppTypography.titleMedium(color: Colors.white),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      AppL10n.t(context, 'account_protected_sub'),
                      style: AppTypography.caption(
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        ProfileSectionTitle(
          title: AppL10n.t(context, 'security_settings'),
          icon: PhosphorIconsDuotone.lockKey,
        ),
        ProfileSectionCard(
          children: [
            ProfileInfoTile(
              icon: PhosphorIconsDuotone.password,
              title: AppL10n.t(context, 'change_password'),
              value: AppL10n.t(context, 'change_password_sub'),
              trailing: const PhosphorIcon(
                PhosphorIconsDuotone.caretRight,
                color: AppColors.textMuted,
                size: 18,
              ),
              onTap: () => _openChangePasswordDialog(context),
            ),
            if (_enableAdvancedSecurityV2) ...[
              const Divider(height: 1),
              ProfileInfoTile(
                icon: PhosphorIconsDuotone.keyhole,
                title: 'Security PIN',
                value: 'Set app PIN protection',
                trailing: const PhosphorIcon(
                  PhosphorIconsDuotone.caretRight,
                  color: AppColors.textMuted,
                  size: 18,
                ),
                onTap: () => _showMessage(context, 'Security PIN opened.'),
              ),
              const Divider(height: 1),
              ProfileInfoTile(
                icon: PhosphorIconsDuotone.fingerprint,
                title: 'Biometric Login',
                value: 'Fingerprint or face recognition',
                trailing: const PhosphorIcon(
                  PhosphorIconsDuotone.caretRight,
                  color: AppColors.textMuted,
                  size: 18,
                ),
                onTap: () => _showMessage(context, 'Biometric login opened.'),
              ),
              const Divider(height: 1),
              ProfileInfoTile(
                icon: PhosphorIconsDuotone.devices,
                title: 'Active Devices',
                value: 'Manage signed-in devices',
                trailing: const PhosphorIcon(
                  PhosphorIconsDuotone.caretRight,
                  color: AppColors.textMuted,
                  size: 18,
                ),
                onTap: () => _showMessage(context, 'Active devices opened.'),
              ),
            ],
          ],
        ),
        if (_enableAdvancedSecurityV2) ...[
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: OutlinedButton.icon(
              onPressed: () =>
                  _showMessage(context, 'Logout from all devices requested.'),
              icon: const PhosphorIcon(
                PhosphorIconsDuotone.signOut,
                size: 19,
                color: AppColors.danger,
              ),
              label: const Text('Logout from All Devices'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.danger,
                side: const BorderSide(color: AppColors.danger),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Future<void> _openChangePasswordDialog(BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (_) => const _ChangePasswordDialog(),
    );

    if (result == true && context.mounted) {
      _showMessage(context, 'Password changed successfully.');
    }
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

class _ChangePasswordDialog extends StatefulWidget {
  const _ChangePasswordDialog();

  @override
  State<_ChangePasswordDialog> createState() => _ChangePasswordDialogState();
}

class _ChangePasswordDialogState extends State<_ChangePasswordDialog> {
  static const AuthRepository _authRepository = AuthRepository();

  final _formKey = GlobalKey<FormState>();
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();

  bool _hideCurrent = true;
  bool _hideNew = true;
  bool _hideConfirm = true;
  bool _isSaving = false;
  String? _errorText;

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSaving || !_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSaving = true;
      _errorText = null;
    });

    try {
      await _authRepository.changePassword(
        currentPassword: _currentController.text,
        newPassword: _newController.text,
      );

      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _errorText = error.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        children: [
          const IconChip(
            icon: PhosphorIconsDuotone.lockKey,
            size: 36,
            iconSize: 18,
            borderRadius: 12,
          ),
          const SizedBox(width: 10),
          Text(
            'Change Password',
            style: AppTypography.titleMedium(),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _currentController,
                obscureText: _hideCurrent,
                decoration: InputDecoration(
                  labelText: 'Current Password',
                  prefixIcon: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12),
                    child: PhosphorIcon(
                      PhosphorIconsDuotone.lock,
                      size: 18,
                      color: AppColors.primary,
                    ),
                  ),
                  prefixIconConstraints: const BoxConstraints(
                    minWidth: 42,
                    minHeight: 42,
                  ),
                  suffixIcon: IconButton(
                    icon: PhosphorIcon(
                      _hideCurrent
                          ? PhosphorIconsDuotone.eyeSlash
                          : PhosphorIconsDuotone.eye,
                      size: 19,
                      color: AppColors.textSoft,
                    ),
                    onPressed: () =>
                        setState(() => _hideCurrent = !_hideCurrent),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Current password is required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _newController,
                obscureText: _hideNew,
                decoration: InputDecoration(
                  labelText: 'New Password',
                  prefixIcon: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12),
                    child: PhosphorIcon(
                      PhosphorIconsDuotone.lockKey,
                      size: 18,
                      color: AppColors.primary,
                    ),
                  ),
                  prefixIconConstraints: const BoxConstraints(
                    minWidth: 42,
                    minHeight: 42,
                  ),
                  suffixIcon: IconButton(
                    icon: PhosphorIcon(
                      _hideNew
                          ? PhosphorIconsDuotone.eyeSlash
                          : PhosphorIconsDuotone.eye,
                      size: 19,
                      color: AppColors.textSoft,
                    ),
                    onPressed: () => setState(() => _hideNew = !_hideNew),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'New password is required';
                  }
                  if (value.length < 8) {
                    return 'Minimum 8 characters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _confirmController,
                obscureText: _hideConfirm,
                decoration: InputDecoration(
                  labelText: 'Confirm New Password',
                  prefixIcon: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12),
                    child: PhosphorIcon(
                      PhosphorIconsDuotone.shieldCheck,
                      size: 18,
                      color: AppColors.primary,
                    ),
                  ),
                  prefixIconConstraints: const BoxConstraints(
                    minWidth: 42,
                    minHeight: 42,
                  ),
                  suffixIcon: IconButton(
                    icon: PhosphorIcon(
                      _hideConfirm
                          ? PhosphorIconsDuotone.eyeSlash
                          : PhosphorIconsDuotone.eye,
                      size: 19,
                      color: AppColors.textSoft,
                    ),
                    onPressed: () =>
                        setState(() => _hideConfirm = !_hideConfirm),
                  ),
                ),
                validator: (value) {
                  if (value != _newController.text) {
                    return 'Passwords do not match';
                  }
                  return null;
                },
              ),
              if (_errorText != null) ...[
                const SizedBox(height: 12),
                Text(
                  _errorText!,
                  style: AppTypography.caption(color: AppColors.danger),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(88, 42)),
          onPressed: _isSaving ? null : _submit,
          child: Text(_isSaving ? 'Saving...' : 'Save'),
        ),
      ],
    );
  }
}
