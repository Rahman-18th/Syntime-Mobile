import 'package:flutter/material.dart';

import '../features/auth/presentation/pages/create_new_password_page.dart';
import '../features/auth/presentation/pages/forgot_password_page.dart';
import '../features/auth/presentation/pages/login_page.dart';
import '../features/auth/presentation/pages/otp_verification_page.dart';
import '../features/auth/presentation/pages/sign_up_page.dart';
import '../features/main_shell/presentation/main_shell_page.dart';
import '../features/notification/presentation/pages/notification_page.dart';
import '../features/payslip/presentation/pages/payslip_page.dart';
import '../features/profile/presentation/pages/edit_personal_information_page.dart';
import '../features/profile/presentation/pages/language_page.dart';
import '../features/profile/presentation/pages/notification_settings_page.dart';
import '../features/profile/presentation/pages/personal_information_page.dart';
import '../features/profile/presentation/pages/security_page.dart';
import '../features/schedule/presentation/pages/schedule_detail_page.dart';
import '../features/splash/presentation/pages/splash_page.dart';
import 'app_routes.dart';

class AppRouter {
  AppRouter._();

  static Map<String, WidgetBuilder> get routes {
    return {
      AppRoutes.splash: (context) => const SplashPage(),
      AppRoutes.login: (context) => const LoginPage(),
      AppRoutes.signUp: (context) => const SignUpPage(),
      AppRoutes.forgotPassword: (context) => const ForgotPasswordPage(),
      AppRoutes.otpVerification: (context) => const OtpVerificationPage(),
      AppRoutes.createNewPassword: (context) => const CreateNewPasswordPage(),
      AppRoutes.notifications: (context) => const NotificationPage(),
      AppRoutes.scheduleDetail: (context) => const ScheduleDetailPage(),
      AppRoutes.payslip: (context) => const PayslipPage(),
      AppRoutes.personalInformation: (context) => const PersonalInformationPage(),
      AppRoutes.editPersonalInformation: (context) => const EditPersonalInformationPage(),
      AppRoutes.notificationSettings: (context) => const NotificationSettingsPage(),
      AppRoutes.security: (context) => const SecurityPage(),
      AppRoutes.language: (context) => const LanguagePage(),
      AppRoutes.main: (context) => const MainShellPage(),
    };
  }
}
