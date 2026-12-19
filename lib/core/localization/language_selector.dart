import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../theme/dsf_theme.dart';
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
  return showDialog<Locale>(
    context: context,
    builder: (dialogContext) => Consumer(
      builder: (context, ref, _) {
        watchLocale(context);
        final current = ref.watch(localeProvider);
        return Dialog(
          insetPadding: const EdgeInsets.all(DsfSpacing.lg),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(DsfRadii.group * 2),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(DsfSpacing.xl),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.translate,
                        color: DsfColors.primary,
                        size: 18,
                      ),
                      const SizedBox(width: DsfSpacing.sm),
                      Expanded(
                        child: Text(
                          tr('Choose language'),
                          style: const TextStyle(
                            color: DsfColors.primary,
                            fontSize: DsfTypography.title,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: tr('Close'),
                        onPressed: () => Navigator.of(dialogContext).pop(),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  const SizedBox(height: DsfSpacing.sm),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final locale in LanguagePreferences.supported) ...[
                        if (locale != LanguagePreferences.supported.first)
                          const SizedBox(width: DsfSpacing.sm),
                        Expanded(
                          child: _LanguageOption(
                            locale: locale,
                            selected: current == locale,
                            onPressed: () {
                              ref.read(localeProvider.notifier).select(locale);
                              Navigator.of(dialogContext).pop(locale);
                            },
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    ),
  );
}

class _LanguageOption extends StatelessWidget {
  const _LanguageOption({
    required this.locale,
    required this.selected,
    required this.onPressed,
  });

  final Locale locale;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final isMyanmar = locale.languageCode == 'my';
    final borderRadius = BorderRadius.circular(DsfRadii.group);
    return Semantics(
      selected: selected,
      child: Material(
        color: selected
            ? DsfColors.primary.withValues(alpha: 0.08)
            : DsfColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: borderRadius,
          side: BorderSide(
            color: selected ? DsfColors.primary : DsfColors.border,
          ),
        ),
        child: InkWell(
          borderRadius: borderRadius,
          onTap: onPressed,
          child: Padding(
            padding: const EdgeInsets.all(DsfSpacing.md),
            child: Column(
              children: [
                ExcludeSemantics(
                  child: Text(
                    isMyanmar ? '🇲🇲' : '🇬🇧',
                    style: const TextStyle(fontSize: 22),
                  ),
                ),
                const SizedBox(height: DsfSpacing.xs),
                Text(
                  isMyanmar ? 'မြန်မာ' : 'English',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: DsfColors.text,
                    fontSize: DsfTypography.section,
                    fontWeight: FontWeight.w600,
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
