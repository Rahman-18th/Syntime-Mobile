import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../../../../app/app_routes.dart';
import '../../../../core/theme/app_design_system.dart';
import '../../../../shared/widgets/app_design_widgets.dart';
import '../../data/repositories/auth_repository.dart';
import '../widgets/modern_auth_widgets.dart';

class OtpVerificationPage extends StatefulWidget {
  const OtpVerificationPage({super.key});

  @override
  State<OtpVerificationPage> createState() => _OtpVerificationPageState();
}

class _OtpVerificationPageState extends State<OtpVerificationPage> {
  static const AuthRepository _repository = AuthRepository();
  static const int _otpLength = 6;

  final List<TextEditingController> controllers = List.generate(
    _otpLength,
    (_) => TextEditingController(),
  );

  String _email = '';
  bool _isVerifying = false;
  bool _isResending = false;
  int _resendSecondsLeft = 60;
  Timer? _resendTimer;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _startResendTimer();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final arg = ModalRoute.of(context)?.settings.arguments;
    if (arg is String && arg.trim().isNotEmpty) {
      _email = arg.trim();
    }
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    for (final controller in controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _startResendTimer() {
    _resendTimer?.cancel();
    setState(() {
      _resendSecondsLeft = 60;
    });

    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      if (_resendSecondsLeft <= 1) {
        timer.cancel();
        setState(() {
          _resendSecondsLeft = 0;
        });
      } else {
        setState(() {
          _resendSecondsLeft--;
        });
      }
    });
  }

  Future<void> _verifyCode() async {
    if (_isVerifying) return;

    if (_email.isEmpty) {
      setState(() {
        _errorMessage = 'Email session missing. Please request a new code.';
      });
      return;
    }

    final code = controllers.map((controller) => controller.text.trim()).join();

    if (code.length < _otpLength) {
      setState(() {
        _errorMessage = 'Please enter the 6-digit verification code.';
      });
      return;
    }

    setState(() {
      _isVerifying = true;
      _errorMessage = null;
    });

    try {
      final resetToken = await _repository.verifyPasswordResetOtp(
        email: _email,
        otp: code,
      );

      if (!mounted) return;

      Navigator.of(context).pushNamed(
        AppRoutes.createNewPassword,
        arguments: resetToken,
      );
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = error.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) {
        setState(() {
          _isVerifying = false;
        });
      }
    }
  }

  Future<void> _resendCode() async {
    if (_isResending || _resendSecondsLeft > 0 || _email.isEmpty) {
      return;
    }

    setState(() {
      _isResending = true;
      _errorMessage = null;
    });

    try {
      await _repository.requestPasswordResetOtp(email: _email);

      if (!mounted) return;

      for (final controller in controllers) {
        controller.clear();
      }
      _startResendTimer();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('A new 6-digit verification code has been sent.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = error.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) {
        setState(() {
          _isResending = false;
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
          const AppAuthStepIndicator(currentStep: 2),
          const SizedBox(height: 22),
          const AuthIllustrationBadge(
            icon: PhosphorIconsDuotone.envelopeOpen,
          ),
          const SizedBox(height: 24),
          AuthCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AuthPageTitle(
                  badgeText: 'Email Verification',
                  badgeIcon: PhosphorIconsDuotone.envelopeSimple,
                  title: 'Enter verification code',
                  subtitle: _email.isNotEmpty
                      ? 'Enter the 6-digit code sent to $_email. Valid for 5 minutes.'
                      : 'We have sent a 6-digit verification code to your email address.',
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(
                    _otpLength,
                    (index) => Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          right: index < _otpLength - 1 ? 6 : 0,
                        ),
                        child: _OtpBox(
                          controller: controllers[index],
                          onChanged: (value) {
                            if (_errorMessage != null) {
                              setState(() => _errorMessage = null);
                            }
                            if (value.isNotEmpty && index < _otpLength - 1) {
                              FocusScope.of(context).nextFocus();
                            }
                            if (value.isEmpty && index > 0) {
                              FocusScope.of(context).previousFocus();
                            }
                          },
                        ),
                      ),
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
                  text: _isVerifying ? 'Verifying...' : 'Verify Code',
                  icon: PhosphorIconsDuotone.sealCheck,
                  isLoading: _isVerifying,
                  onPressed: _verifyCode,
                ),
                const SizedBox(height: 14),
                Center(
                  child: TextButton.icon(
                    onPressed:
                        (_resendSecondsLeft > 0 || _isResending)
                            ? null
                            : _resendCode,
                    icon: PhosphorIcon(
                      PhosphorIconsDuotone.arrowsClockwise,
                      size: 16,
                      color: (_resendSecondsLeft > 0 || _isResending)
                          ? AppColors.textMuted
                          : AppColors.primaryDark,
                    ),
                    label: Text(
                      _isResending
                          ? 'Sending...'
                          : _resendSecondsLeft > 0
                              ? 'Resend Code (${_resendSecondsLeft}s)'
                              : 'Resend Code',
                      style: AppTypography.bodyBold(
                        color: (_resendSecondsLeft > 0 || _isResending)
                            ? AppColors.textMuted
                            : AppColors.primaryDark,
                      ).copyWith(fontSize: 13),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OtpBox extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  const _OtpBox({
    required this.controller,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: TextField(
        controller: controller,
        textAlign: TextAlign.center,
        keyboardType: TextInputType.number,
        maxLength: 1,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
        ],
        onChanged: onChanged,
        style: AppTypography.tabular(size: 20, weight: FontWeight.w800),
        decoration: InputDecoration(
          counterText: '',
          contentPadding: EdgeInsets.zero,
          filled: true,
          fillColor: AppColors.surface,
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
              color: AppColors.primary,
              width: 1.6,
            ),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }
}
