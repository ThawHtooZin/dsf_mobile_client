import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class LanguagePreferences {
  const LanguagePreferences([this.storage = const FlutterSecureStorage()]);

  final FlutterSecureStorage storage;
  static const _key = 'dsf_ui_language';
  static const supported = [Locale('my'), Locale('en')];
  static const fallback = Locale('my');

  static Locale parse(String? code) =>
      code == 'en' ? const Locale('en') : fallback;

  Future<Locale> read() async {
    try {
      return parse(
        await storage.read(key: _key).timeout(const Duration(seconds: 2)),
      );
    } catch (_) {
      return fallback;
    }
  }

  Future<void> write(Locale locale) =>
      storage.write(key: _key, value: locale.languageCode);
}
