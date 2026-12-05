import 'package:flutter/material.dart';

import '../../../../app/app_routes.dart';
import '../../data/repositories/auth_repository.dart';
import '../widgets/modern_auth_widgets.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  static const AuthRepository _repository = AuthRepository();

  final TextEditingController emailController = TextEditingController();
  bool isLoading = false;

  @override
  void dispose() {
    emailController.dispose();
    super.dispose();
  }

  Future<void> _sendCode() async {
    if (isLoading) return;

    final email = emailController.text.trim();
    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

    if (email.isEmpty || !emailRegex.hasMatch(email)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid email address.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final message = await _repository.requestPasswordResetOtp(
        email: email,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
        ),
      );

      Navigator.of(context).pushNamed(
        AppRoutes.otpVerification,
        arguments: email,
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error.toString().replaceFirst('Exception: ', ''),
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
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
          const SizedBox(height: 20),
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
                      'Enter your email address and we will send a 6-digit verification code to reset your password.',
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
                  text: isLoading ? 'Sending...' : 'Send Code',
                  icon: Icons.mark_email_read_rounded,
                  onPressed: () {
                    if (!isLoading) {
                      _sendCode();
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