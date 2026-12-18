# dsf_mobile_client

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Mobile localization

The interface supports Burmese (`my`) and English (`en`). Burmese is the
first-launch default. The globe in the Home app bar opens the language selector.
The device preference is stored separately from authentication.

Edit the paired catalogs in `lib/l10n/app_en.arb` and
`lib/l10n/app_my.arb`. Prefer generated `AppLocalizations` getters for new
widgets. The source-text bridge supports existing copy during migration.
After changing the catalogs, run

```sh
python3 tool/generate_translation_lookup.py
flutter gen-l10n
flutter analyze
flutter test
```

Keep placeholders identical in both languages. Existing API content and files
retain their original language unless the API supplies a translated variant.
Certificate language remains independently selectable.
