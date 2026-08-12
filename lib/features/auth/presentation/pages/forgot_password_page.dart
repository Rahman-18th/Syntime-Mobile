import 'package:flutter/material.dart';

import '../../../../app/app_routes.dart';
import '../widgets/modern_auth_widgets.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final TextEditingController emailController = TextEditingController();

  @override
  void dispose() {
    emailController.dispose();
    super.dispose();
  }

  void _sendCode() {
    if (emailController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter your email address.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    Navigator.of(context).pushNamed(AppRoutes.otpVerification);
  }

  @override
  Widget build(BuildContext context) {
    return ModernAuthScaffold(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AuthIllustrationBadge(
            icon: Icons.lock_reset_rounded,
          ),
          const SizedBox(height: 28),

          AuthCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AuthPageTitle(
                  badgeText: 'Account Recovery',
                  title: 'Forgot password',
                  subtitle:
                      'Enter your email address and we will send a verification code to reset your password.',
                ),
                const SizedBox(height: 28),

                AuthTextField(
                  label: 'Email Address',
                  hintText: 'Enter your email',
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  icon: Icons.email_outlined,
                ),
                const SizedBox(height: 24),

                PrimaryGradientButton(
                  text: 'Send Code',
                  icon: Icons.mark_email_read_rounded,
                  onPressed: _sendCode,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}