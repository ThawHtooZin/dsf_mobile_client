import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/localization/language_preferences.dart';
import '../core/localization/locale_provider.dart';
import '../l10n/app_localizations.dart';
import '../core/theme/dsf_theme.dart';
import '../routing/app_router.dart';
import '../features/notifications/presentation/providers/notification_provider.dart';

class DsfApp extends ConsumerWidget {
  const DsfApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(notificationInboxProvider.select((state) => state.userId));
    return MaterialApp.router(
      title: 'Dhamma School Foundation',
      locale: ref.watch(localeProvider),
      supportedLocales: LanguagePreferences.supported,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      debugShowCheckedModeBanner: false,
      theme: DsfTheme.light,
      routerConfig: ref.watch(appRouterProvider),
    );
  }
}
