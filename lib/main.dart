import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/dsf_app.dart';
import 'core/localization/language_preferences.dart';
import 'core/localization/locale_provider.dart';
import 'core/network/loading_deadline.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final locale = await const LanguagePreferences().read();
  runApp(
    ProviderScope(
      retry: noLoadingRetry,
      overrides: [initialLanguageProvider.overrideWithValue(locale)],
      child: const DsfApp(),
    ),
  );
}
