import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../../../../app/app_routes.dart';
import '../../../../shared/widgets/app_design_widgets.dart';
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
  String? _errorMessage;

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
      setState(() {
        _errorMessage = 'Please enter a valid email address.';
      });
      return;
    }

    setState(() {
      isLoading = true;
      _errorMessage = null;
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
          const AppAuthStepIndicator(currentStep: 1),
          const SizedBox(height: 22),
          const AuthIllustrationBadge(
            icon: PhosphorIconsDuotone.keyhole,
          ),
          const SizedBox(height: 24),
          AuthCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AuthPageTitle(
                  badgeText: 'Account Recovery',
                  badgeIcon: PhosphorIconsDuotone.shieldCheck,
                  title: 'Forgot password',
                  subtitle:
                      'Enter your email address and we will send a 6-digit verification code to reset your password.',
                ),
                const SizedBox(height: 24),
                AuthTextField(
                  label: 'Email Address',
                  hintText: 'Enter your email',
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  icon: PhosphorIconsDuotone.envelopeSimple,
                  onChanged: (_) {
                    if (_errorMessage != null) {
                      setState(() => _errorMessage = null);
                    }
                  },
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
                  text: isLoading ? 'Sending...' : 'Send Code',
                  icon: PhosphorIconsDuotone.paperPlaneTilt,
                  isLoading: isLoading,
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
