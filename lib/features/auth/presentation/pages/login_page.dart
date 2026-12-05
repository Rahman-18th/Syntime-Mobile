import 'package:flutter/material.dart';

import '../../../../app/app_routes.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/l10n/app_localizations.dart';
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

  final TextEditingController emailController =
  TextEditingController();

  final TextEditingController passwordController =
  TextEditingController();

  bool isPasswordHidden = true;
  bool rememberMe = false;
  bool isLoading = false;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (isLoading) return;

    final email = emailController.text.trim();
    final password = passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Email and password are required.',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );

      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final user = await _repository.login(
        email: email,
        password: password,
      );

      if (!mounted) return;

      debugPrint(
        'Login success: ${user.email}',
      );

      debugPrint(
        'Employee: ${user.fullName}',
      );

      debugPrint(
        'Employee ID: ${user.employeeId}',
      );

      Navigator.of(context).pushNamedAndRemoveUntil(
        AppRoutes.main,
            (route) => false,
      );
    } catch (error) {
      if (!mounted) return;

      var message = error.toString();

      message = message.replaceFirst(
        'Exception: ',
        '',
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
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
          const AuthBrandHeader(),
          const SizedBox(height: 34),

          AuthCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AuthPageTitle(
                  badgeText: 'Employee Attendance',
                  title: AppL10n.t(context, 'welcome_back'),
                  subtitle: AppL10n.t(context, 'welcome_sub'),
                ),
                const SizedBox(height: 28),

                AuthTextField(
                  label: AppL10n.t(context, 'email_address'),
                  hintText: AppL10n.t(context, 'enter_email'),
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  icon: Icons.email_outlined,
                ),
                const SizedBox(height: 16),

                AuthTextField(
                  label: AppL10n.t(context, 'password'),
                  hintText: AppL10n.t(context, 'enter_password'),
                  controller: passwordController,
                  icon: Icons.lock_outline_rounded,
                  obscureText: isPasswordHidden,
                  suffixIcon: IconButton(
                    onPressed: () {
                      setState(() {
                        isPasswordHidden =
                        !isPasswordHidden;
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

                const SizedBox(height: 14),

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
                            borderRadius:
                            BorderRadius.circular(6),
                          ),
                          onChanged: (value) {
                            setState(() {
                              rememberMe =
                                  value ?? false;
                            });
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Text(
                          'Remember me',
                          style: TextStyle(
                            color: AppColors.textSoft,
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ] else
                      const Spacer(),

                    TextButton(
                      onPressed: () {
                        Navigator.of(context).pushNamed(
                          AppRoutes.forgotPassword,
                        );
                      },
                      child: Text(
                        AppL10n.t(context, 'forgot_q'),
                        style: const TextStyle(
                          color: AppColors.primaryDark,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                PrimaryGradientButton(
                  text: isLoading
                      ? AppL10n.t(context, 'signing_in')
                      : AppL10n.t(context, 'sign_in'),
                  icon: Icons.login_rounded,
                  onPressed: () {
                    if (!isLoading) {
                      _handleLogin();
                    }
                  },
                ),

                // TODO: Re-enable Google Sign In once OAuth flow is connected to backend.
                if (_enablePlaceholderAuthFlows) ...[
                  const SizedBox(height: 24),
                  const AuthDivider(),
                  const SizedBox(height: 18),

                  SocialAuthButton(
                    onTap: () {
                      ScaffoldMessenger.of(context)
                          .showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Google Sign In will be connected later.',
                          ),
                          behavior:
                          SnackBarBehavior.floating,
                        ),
                      );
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
    return const Center(
      child: Text.rich(
        TextSpan(
          text: 'By signing in, you agree to our ',
          style: TextStyle(
            color: AppColors.textSoft,
            fontSize: 12,
            height: 1.5,
            fontWeight: FontWeight.w600,
          ),
          children: [
            TextSpan(
              text: 'Terms',
              style: TextStyle(
                color: AppColors.primaryDark,
                fontWeight: FontWeight.w900,
              ),
            ),
            TextSpan(text: ' & '),
            TextSpan(
              text: 'Privacy Policy',
              style: TextStyle(
                color: AppColors.primaryDark,
                fontWeight: FontWeight.w900,
              ),
            ),
            TextSpan(text: '.'),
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
        crossAxisAlignment:
        WrapCrossAlignment.center,
        children: [
          const Text(
            "Don't have an account?",
            style: TextStyle(
              color: AppColors.textSoft,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pushNamed(
                AppRoutes.signUp,
              );
            },
            child: const Text(
              'Sign Up',
              style: TextStyle(
                color: AppColors.primaryDark,
                fontSize: 14,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }
}