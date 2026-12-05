import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../../../../app/app_routes.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_design_system.dart';
import '../../data/repositories/auth_repository.dart';
import '../widgets/modern_auth_widgets.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  static const AuthRepository _repository = AuthRepository();
  // TODO: Re-enable Sign Up and Google Sign In once employee self-registration / OAuth are supported.
  static const bool _enablePlaceholderAuthFlows = false;

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  bool isPasswordHidden = true;
  bool rememberMe = false;
  bool isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void _clearError() {
    if (_errorMessage != null) {
      setState(() => _errorMessage = null);
    }
  }

  Future<void> _handleLogin() async {
    if (isLoading) return;

    final email = emailController.text.trim();
    final password = passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      setState(() {
        _errorMessage = 'Email and password are required.';
      });
      return;
    }

    setState(() {
      isLoading = true;
      _errorMessage = null;
    });

    try {
      final user = await _repository.login(
        email: email,
        password: password,
      );

      if (!mounted) return;

      debugPrint('Login success: ${user.email}');
      debugPrint('Employee: ${user.fullName}');
      debugPrint('Employee ID: ${user.employeeId}');

      Navigator.of(context).pushNamedAndRemoveUntil(
        AppRoutes.main,
        (route) => false,
      );
    } catch (error) {
      if (!mounted) return;

      final message = error.toString().replaceFirst('Exception: ', '');
      setState(() {
        _errorMessage = message;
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
          const AuthBrandHeader(),
          const SizedBox(height: 26),
          AuthCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AuthPageTitle(
                  badgeText: 'Employee Attendance',
                  badgeIcon: PhosphorIconsDuotone.shieldCheck,
                  title: AppL10n.t(context, 'welcome_back'),
                  subtitle: AppL10n.t(context, 'welcome_sub'),
                ),
                const SizedBox(height: 24),
                AuthTextField(
                  label: AppL10n.t(context, 'email_address'),
                  hintText: AppL10n.t(context, 'enter_email'),
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  icon: PhosphorIconsDuotone.envelopeSimple,
                  onChanged: (_) => _clearError(),
                ),
                const SizedBox(height: 16),
                AuthTextField(
                  label: AppL10n.t(context, 'password'),
                  hintText: AppL10n.t(context, 'enter_password'),
                  controller: passwordController,
                  icon: PhosphorIconsDuotone.lockKey,
                  obscureText: isPasswordHidden,
                  onChanged: (_) => _clearError(),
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
                const SizedBox(height: 10),
                Row(
                  children: [
                    // TODO: Wire Remember Me preference when session persistence options are added.
                    if (_enablePlaceholderAuthFlows) ...[
                      SizedBox(
                        width: 22,
                        height: 22,
                        child: Checkbox(
                          value: rememberMe,
                          activeColor: AppColors.primary,
                          side: const BorderSide(
                            color: AppColors.border,
                            width: 1.4,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                          onChanged: (value) {
                            setState(() {
                              rememberMe = value ?? false;
                            });
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Remember me',
                          style: AppTypography.caption(
                            color: AppColors.textSoft,
                          ).copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ] else
                      const Spacer(),
                    TextButton.icon(
                      style: TextButton.styleFrom(
                        minimumSize: const Size(0, 40),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                      ),
                      onPressed: () {
                        Navigator.of(context).pushNamed(
                          AppRoutes.forgotPassword,
                        );
                      },
                      icon: const PhosphorIcon(
                        PhosphorIconsDuotone.keyhole,
                        size: 15,
                        color: AppColors.primaryDark,
                      ),
                      label: Text(
                        AppL10n.t(context, 'forgot_q'),
                        style: AppTypography.bodyBold(
                          color: AppColors.primaryDark,
                        ).copyWith(fontSize: 13),
                      ),
                    ),
                  ],
                ),
                if (_errorMessage != null) ...[
                  const SizedBox(height: 10),
                  AuthInlineErrorBanner(
                    message: _errorMessage!,
                    onDismiss: _clearError,
                  ),
                ],
                const SizedBox(height: 18),
                PrimaryGradientButton(
                  text: isLoading
                      ? AppL10n.t(context, 'signing_in')
                      : AppL10n.t(context, 'sign_in'),
                  icon: PhosphorIconsDuotone.signIn,
                  isLoading: isLoading,
                  onPressed: _handleLogin,
                ),
                // TODO: Re-enable Google Sign In once OAuth flow is connected to backend.
                if (_enablePlaceholderAuthFlows) ...[
                  const SizedBox(height: 24),
                  const AuthDivider(),
                  const SizedBox(height: 18),
                  SocialAuthButton(
                    onTap: () {
                      setState(() {
                        _errorMessage = 'Google Sign In will be connected later.';
                      });
                    },
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),
          const _TermsAndPrivacyText(),
          // TODO: Re-enable Sign Up prompt once HR self-registration policy allows it.
          if (_enablePlaceholderAuthFlows) ...[
            const SizedBox(height: 10),
            const _SignUpPrompt(),
          ],
        ],
      ),
    );
  }
}

class _TermsAndPrivacyText extends StatelessWidget {
  const _TermsAndPrivacyText();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text.rich(
        TextSpan(
          text: 'By signing in, you agree to our ',
          style: AppTypography.caption().copyWith(height: 1.5),
          children: [
            TextSpan(
              text: 'Terms',
              style: AppTypography.caption(color: AppColors.primaryDark)
                  .copyWith(fontWeight: FontWeight.w800),
            ),
            const TextSpan(text: ' & '),
            TextSpan(
              text: 'Privacy Policy',
              style: AppTypography.caption(color: AppColors.primaryDark)
                  .copyWith(fontWeight: FontWeight.w800),
            ),
            const TextSpan(text: '.'),
          ],
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}

class _SignUpPrompt extends StatelessWidget {
  const _SignUpPrompt();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            "Don't have an account?",
            style: AppTypography.bodyBold(color: AppColors.textSoft),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pushNamed(
                AppRoutes.signUp,
              );
            },
            child: Text(
              'Sign Up',
              style: AppTypography.bodyBold(color: AppColors.primaryDark),
            ),
          ),
        ],
      ),
    );
  }
}
