import 'package:flutter/material.dart';

import 'app/syntime_app.dart';
import 'core/l10n/app_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppLanguageController.load();
  runApp(const SynTimeApp());
}