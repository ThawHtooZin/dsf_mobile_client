import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/dsf_app.dart';
import 'app/launch_screen.dart';
import 'core/localization/language_preferences.dart';
import 'core/localization/locale_provider.dart';
import 'core/network/loading_deadline.dart';
import 'core/startup/landing_launch.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final locale = await const LanguagePreferences().read();
  final initialLocation = await const LandingLaunch().initialLocation();
  runApp(
    ProviderScope(
      retry: noLoadingRetry,
      overrides: [
        initialLanguageProvider.overrideWithValue(locale),
        initialLocationProvider.overrideWithValue(initialLocation),
      ],
      child: const LaunchScreen(child: DsfApp()),
    ),
  );
}
