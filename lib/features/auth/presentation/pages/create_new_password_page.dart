import 'package:flutter/material.dart';

import '../../../../app/app_routes.dart';
import '../../../../core/constants/app_colors.dart';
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
      _showMessage('Reset session is invalid. Please request a new code.');
      return;
    }

    final newPassword = passwordController.text;
    final confirmPassword = confirmPasswordController.text;

    if (newPassword.isEmpty || confirmPassword.isEmpty) {
      _showMessage('Please complete all password fields.');
      return;
    }

    if (newPassword.length < 8) {
      _showMessage('New password must be at least 8 characters.');
      return;
    }

    if (newPassword != confirmPassword) {
      _showMessage('Password confirmation does not match.');
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      await _repository.resetPassword(
        resetToken: _resetToken,
        newPassword: newPassword,
      );

      if (!mounted) return;

      _showMessage('Password updated successfully. Please sign in.');

      Navigator.of(context).pushNamedAndRemoveUntil(
        AppRoutes.login,
        (route) => false,
      );
    } catch (error) {
      if (!mounted) return;
      _showMessage(error.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ModernAuthScaffold(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AuthBackButton(),
          const SizedBox(height: 34),
          const AuthIllustrationBadge(
            icon: Icons.password_rounded,
          ),
          const SizedBox(height: 30),

          AuthCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AuthPageTitle(
                  badgeText: 'Secure Your Account',
                  title: 'Create new password',
                  subtitle:
                      'Create a strong new password to secure your SynTime account.',
                ),
                const SizedBox(height: 28),

                AuthTextField(
                  label: 'New Password',
                  hintText: 'Enter new password',
                  controller: passwordController,
                  icon: Icons.lock_outline_rounded,
                  obscureText: isPasswordHidden,
                  suffixIcon: IconButton(
                    onPressed: () {
                      setState(() {
                        isPasswordHidden = !isPasswordHidden;
                      });
                    },
                    icon: Icon(
                      isPasswordHidden
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: AppColors.textMuted,
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                AuthTextField(
                  label: 'Confirm Password',
                  hintText: 'Confirm new password',
                  controller: confirmPasswordController,
                  icon: Icons.lock_outline_rounded,
                  obscureText: isConfirmPasswordHidden,
                  suffixIcon: IconButton(
                    onPressed: () {
                      setState(() {
                        isConfirmPasswordHidden = !isConfirmPasswordHidden;
                      });
                    },
                    icon: Icon(
                      isConfirmPasswordHidden
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: AppColors.textMuted,
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                PrimaryGradientButton(
                  text: isLoading ? 'Updating...' : 'Update Password',
                  icon: Icons.check_circle_rounded,
                  onPressed: () {
                    if (!isLoading) {
                      _updatePassword();
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}