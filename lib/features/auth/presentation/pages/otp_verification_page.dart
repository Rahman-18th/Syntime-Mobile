import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../app/app_routes.dart';
import '../../../../core/constants/app_colors.dart';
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
      _showMessage('Email session missing. Please request a new code.');
      return;
    }

    final code = controllers.map((controller) => controller.text.trim()).join();

    if (code.length < _otpLength) {
      _showMessage('Please enter the 6-digit verification code.');
      return;
    }

    setState(() {
      _isVerifying = true;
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
      _showMessage(error.toString().replaceFirst('Exception: ', ''));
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
    });

    try {
      await _repository.requestPasswordResetOtp(email: _email);

      if (!mounted) return;

      for (final controller in controllers) {
        controller.clear();
      }
      _startResendTimer();
      _showMessage('A new 6-digit verification code has been sent.');
    } catch (error) {
      if (!mounted) return;
      _showMessage(error.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) {
        setState(() {
          _isResending = false;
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
          const SizedBox(height: 20),
          const AuthIllustrationBadge(
            icon: Icons.mark_email_read_rounded,
          ),
          const SizedBox(height: 28),

          AuthCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AuthPageTitle(
                  badgeText: 'Email Verification',
                  title: 'Enter verification code',
                  subtitle: _email.isNotEmpty
                      ? 'Enter the 6-digit code sent to $_email. Valid for 5 minutes.'
                      : 'We have sent a 6-digit verification code to your email address.',
                ),
                const SizedBox(height: 28),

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

                const SizedBox(height: 24),

                PrimaryGradientButton(
                  text: _isVerifying ? 'Verifying...' : 'Verify Code',
                  icon: Icons.verified_rounded,
                  onPressed: () {
                    if (!_isVerifying) {
                      _verifyCode();
                    }
                  },
                ),

                const SizedBox(height: 18),

                Center(
                  child: TextButton(
                    onPressed:
                        (_resendSecondsLeft > 0 || _isResending) ? null : _resendCode,
                    child: Text(
                      _isResending
                          ? 'Sending...'
                          : _resendSecondsLeft > 0
                              ? 'Resend Code (${_resendSecondsLeft}s)'
                              : 'Resend Code',
                      style: TextStyle(
                        color: (_resendSecondsLeft > 0 || _isResending)
                            ? AppColors.textMuted
                            : AppColors.primaryDark,
                        fontWeight: FontWeight.w900,
                      ),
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
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w900,
          color: AppColors.textDark,
        ),
        decoration: InputDecoration(
          counterText: '',
          contentPadding: EdgeInsets.zero,
          filled: true,
          fillColor: AppColors.background,
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(
              color: AppColors.border.withValues(alpha: 0.85),
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
              color: AppColors.primary,
              width: 1.5,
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