import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../../../../app/app_routes.dart';
import '../../../../core/theme/app_design_system.dart';
import '../../../../shared/widgets/app_design_widgets.dart';
import '../../data/repositories/auth_repository.dart';
import '../widgets/modern_auth_widgets.dart';

class CreateNewPasswordPage extends StatefulWidget {
  const CreateNewPasswordPage({super.key});

  @override
  State<CreateNewPasswordPage> createState() => _CreateNewPasswordPageState();
}

class _CreateNewPasswordPageState extends State<CreateNewPasswordPage> {
  static const AuthRepository _repository = AuthRepository();

  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  String _resetToken = '';
  bool isPasswordHidden = true;
  bool isConfirmPasswordHidden = true;
  bool isLoading = false;
  String? _errorMessage;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final arg = ModalRoute.of(context)?.settings.arguments;
    if (arg is String && arg.trim().isNotEmpty) {
      _resetToken = arg.trim();
    }
  }

  @override
  void dispose() {
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _updatePassword() async {
    if (isLoading) return;

    if (_resetToken.isEmpty) {
      setState(() {
        _errorMessage =
            'Reset session is invalid. Please request a new code.';
      });
      return;
    }

    final newPassword = passwordController.text;
    final confirmPassword = confirmPasswordController.text;

    if (newPassword.isEmpty || confirmPassword.isEmpty) {
      setState(() {
        _errorMessage = 'Please complete all password fields.';
      });
      return;
    }

    if (newPassword.length < 8) {
      setState(() {
        _errorMessage = 'New password must be at least 8 characters.';
      });
      return;
    }

    if (newPassword != confirmPassword) {
      setState(() {
        _errorMessage = 'Password confirmation does not match.';
      });
      return;
    }

    setState(() {
      isLoading = true;
      _errorMessage = null;
    });

    try {
      await _repository.resetPassword(
        resetToken: _resetToken,
        newPassword: newPassword,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Password updated successfully. Please sign in.'),
          behavior: SnackBarBehavior.floating,
        ),
      );

      Navigator.of(context).pushNamedAndRemoveUntil(
        AppRoutes.login,
        (route) => false,
      );
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = error.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ModernAuthScaffold(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AuthBackButton(),
          const SizedBox(height: 18),
          const AppAuthStepIndicator(currentStep: 3),
          const SizedBox(height: 22),
          const AuthIllustrationBadge(
            icon: PhosphorIconsDuotone.password,
          ),
          const SizedBox(height: 24),
          AuthCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AuthPageTitle(
                  badgeText: 'Secure Your Account',
                  badgeIcon: PhosphorIconsDuotone.shieldCheck,
                  title: 'Create new password',
                  subtitle:
                      'Create a strong new password to secure your SynTime account.',
                ),
                const SizedBox(height: 24),
                AuthTextField(
                  label: 'New Password',
                  hintText: 'Enter new password',
                  controller: passwordController,
                  icon: PhosphorIconsDuotone.lockKey,
                  obscureText: isPasswordHidden,
                  onChanged: (_) {
                    if (_errorMessage != null) {
                      setState(() => _errorMessage = null);
                    }
                  },
                  suffixIcon: IconButton(
                    onPressed: () {
                      setState(() {
                        isPasswordHidden = !isPasswordHidden;
                      });
                    },
                    icon: PhosphorIcon(
                      isPasswordHidden
                          ? PhosphorIconsDuotone.eyeSlash
                          : PhosphorIconsDuotone.eye,
                      color: AppColors.textSoft,
                      size: 20,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                AuthTextField(
                  label: 'Confirm Password',
                  hintText: 'Confirm new password',
                  controller: confirmPasswordController,
                  icon: PhosphorIconsDuotone.lockKey,
                  obscureText: isConfirmPasswordHidden,
                  onChanged: (_) {
                    if (_errorMessage != null) {
                      setState(() => _errorMessage = null);
                    }
                  },
                  suffixIcon: IconButton(
                    onPressed: () {
                      setState(() {
                        isConfirmPasswordHidden = !isConfirmPasswordHidden;
                      });
                    },
                    icon: PhosphorIcon(
                      isConfirmPasswordHidden
                          ? PhosphorIconsDuotone.eyeSlash
                          : PhosphorIconsDuotone.eye,
                      color: AppColors.textSoft,
                      size: 20,
                    ),
                  ),
                ),
                if (_errorMessage != null) ...[
                  const SizedBox(height: 14),
                  AuthInlineErrorBanner(
                    message: _errorMessage!,
                    onDismiss: () => setState(() => _errorMessage = null),
                  ),
                ],
                const SizedBox(height: 22),
                PrimaryGradientButton(
                  text: isLoading ? 'Updating...' : 'Update Password',
                  icon: PhosphorIconsDuotone.checkCircle,
                  isLoading: isLoading,
                  onPressed: _updatePassword,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
