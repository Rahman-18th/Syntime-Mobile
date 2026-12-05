import 'package:flutter/material.dart';

import '../core/l10n/app_localizations.dart';
import '../core/network/api_client.dart';
import 'app_router.dart';
import 'app_routes.dart';
import 'app_theme.dart';

class SynTimeApp extends StatelessWidget {
  const SynTimeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AppLanguageScope(
      notifier: AppLanguageController.currentCode,
      child: MaterialApp(
        navigatorKey: ApiClient.navigatorKey,
        title: 'SynTime',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        initialRoute: AppRoutes.splash,
        routes: AppRouter.routes,
      ),
    );
  }
}