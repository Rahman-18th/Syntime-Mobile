import 'package:flutter/material.dart';

import '../../../../app/app_routes.dart';
import '../../../auth/data/repositories/auth_repository.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() =>
      _SplashPageState();
}

class _SplashPageState
    extends State<SplashPage> {
  final AuthRepository _authRepository =
  const AuthRepository();
  Future<void> _handleLogout() async {
    await _authRepository.logout();

    if (!mounted) return;

    Navigator.of(context)
        .pushNamedAndRemoveUntil(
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
    // Biar splash tetap kelihatan sebentar.
    await Future.delayed(
      const Duration(milliseconds: 800),
    );

    final hasSession =
    await _authRepository.hasSession();

    if (!mounted) return;

    if (hasSession) {
      Navigator.of(context)
          .pushNamedAndRemoveUntil(
        AppRoutes.main,
            (route) => false,
      );

      return;
    }

    _handleLogout();
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}