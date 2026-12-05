import 'package:flutter/material.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../../../../app/app_routes.dart';
import '../../../../core/theme/app_design_system.dart';
import '../../../../shared/widgets/app_design_widgets.dart';
import '../../../auth/data/repositories/auth_repository.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  final AuthRepository _authRepository = const AuthRepository();

  Future<void> _handleLogout() async {
    await _authRepository.logout();

    if (!mounted) return;

    Navigator.of(context).pushNamedAndRemoveUntil(
      AppRoutes.login,
      (route) => false,
    );
  }

  @override
  void initState() {
    super.initState();
    _checkSession();
  }

  Future<void> _checkSession() async {
    try {
      await Future.delayed(
        const Duration(milliseconds: 800),
      );

      final isSessionValid = await _authRepository.validateSession();

      if (!mounted) return;

      if (isSessionValid) {
        Navigator.of(context).pushNamedAndRemoveUntil(
          AppRoutes.main,
          (route) => false,
        );
        return;
      }
    } catch (_) {
      // Invalid/expired token or unreachable session -> clear and route to login.
    }

    await _handleLogout();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: AppMeshBackground(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                GlassCard(
                  variant: GlassCardVariant.light,
                  borderRadius: 32,
                  padding: const EdgeInsets.all(14),
                  child: Container(
                    width: 82,
                    height: 82,
                    decoration: BoxDecoration(
                      gradient: AppColors.heroGradient,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: AppShadows.emeraldGlow,
                    ),
                    alignment: Alignment.center,
                    child: const PhosphorIcon(
                      PhosphorIconsDuotone.clockCountdown,
                      color: Colors.white,
                      size: 42,
                      duotoneSecondaryOpacity: 0.36,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'SynTime',
                  style: AppTypography.headline().copyWith(
                    fontSize: 30,
                    letterSpacing: -0.8,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Smart Employee Attendance',
                  style: AppTypography.caption(),
                ),
                const SizedBox(height: 28),
                const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.6,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
