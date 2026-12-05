import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../../../../app/app_routes.dart';
import '../../../../core/theme/app_design_system.dart';
import '../widgets/modern_auth_widgets.dart';

// TODO: Placeholder page hidden from LoginPage because employee accounts are provisioned by HR via Web Admin.
class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final TextEditingController fullNameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  bool isPasswordHidden = true;

  @override
  void dispose() {
    fullNameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void _handleSignUp() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Sign Up will be connected to API later.'),
        behavior: SnackBarBehavior.floating,
      ),
    );

    Navigator.of(context).pushNamedAndRemoveUntil(
      AppRoutes.login,
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ModernAuthScaffold(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AuthBrandHeader(),
          const SizedBox(height: 22),
          AuthCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AuthPageTitle(
                  badgeText: 'New Employee Account',
                  badgeIcon: PhosphorIconsDuotone.userPlus,
                  title: 'Create account',
                  subtitle:
                      'Register your account to start managing attendance with SynTime.',
                ),
                const SizedBox(height: 24),
                AuthTextField(
                  label: 'Full Name',
                  hintText: 'Enter your full name',
                  controller: fullNameController,
                  icon: PhosphorIconsDuotone.user,
                ),
                const SizedBox(height: 16),
                AuthTextField(
                  label: 'Email Address',
                  hintText: 'Enter your email',
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  icon: PhosphorIconsDuotone.envelopeSimple,
                ),
                const SizedBox(height: 16),
                AuthTextField(
                  label: 'Password',
                  hintText: 'Create your password',
                  controller: passwordController,
                  icon: PhosphorIconsDuotone.lockKey,
                  obscureText: isPasswordHidden,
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
                const SizedBox(height: 24),
                PrimaryGradientButton(
                  text: 'Create Account',
                  icon: PhosphorIconsDuotone.userPlus,
                  onPressed: _handleSignUp,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const _LoginPrompt(),
        ],
      ),
    );
  }
}

class _LoginPrompt extends StatelessWidget {
  const _LoginPrompt();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            'Already have an account?',
            style: AppTypography.bodyBold(color: AppColors.textSoft),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pushNamedAndRemoveUntil(
                AppRoutes.login,
                (route) => false,
              );
            },
            child: Text(
              'Sign In',
              style: AppTypography.bodyBold(color: AppColors.primaryDark),
            ),
          ),
        ],
      ),
    );
  }
}
