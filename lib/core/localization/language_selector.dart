import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'language_preferences.dart';
import 'locale_provider.dart';
import 'translations.dart';

class LanguageAction extends ConsumerWidget {
  const LanguageAction({super.key, this.color});

  final Color? color;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    watchLocale(context);
    return IconButton(
      tooltip: tr('Choose language'),
      color: color,
      icon: const Icon(Icons.language),
      onPressed: () {
        showLanguagePicker(context, ref);
      },
    );
  }
}

Future<Locale?> showLanguagePicker(BuildContext context, WidgetRef ref) {
  return showModalBottomSheet<Locale>(
    context: context,
    builder: (sheetContext) => Consumer(
      builder: (context, ref, _) {
        watchLocale(context);
        final current = ref.watch(localeProvider);
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(title: Text(tr('Choose language'))),
              for (final locale in LanguagePreferences.supported)
                ListTile(
                  title: Text(locale.languageCode == 'my' ? 'မြန်မာ' : 'English'),
                  trailing: current == locale ? const Icon(Icons.check) : null,
                  selected: current == locale,
                  onTap: () {
                    ref.read(localeProvider.notifier).select(locale);
                    Navigator.of(sheetContext).pop(locale);
                  },
                ),
            ],
          ),
        );
      },
    ),
  );
}
