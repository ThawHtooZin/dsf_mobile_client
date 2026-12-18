import 'package:flutter/material.dart';

abstract final class DsfColors {
  static const primary = Color(0xFF126B36);
  static const landingStart = Color(0xFF2FC65C);
  static const landingEnd = Color(0xFF008343);
  static const landingAction = Color(0xFFFFF9EA);
  static const background = Color(0xFFF6F7F9);
  static const surface = Colors.white;
  static const border = Color(0xFFE3E9E8);
  static const text = Color(0xFF202820);
  static const mutedText = Color(0xFF68716A);
}

abstract final class DsfSpacing {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;
  static const xxl = 32.0;
}

abstract final class DsfRadii {
  static const card = 8.0;
  static const group = 12.0;
  static const pill = 20.0;
}

abstract final class DsfTypography {
  static const smallLabel = 11.0;
  static const caption = 12.0;
  static const label = 14.0;
  static const body = 16.0;
  static const section = 18.0;
  static const title = 20.0;
  static const heading = 24.0;
  static const display = 28.0;
  static const hero = 32.0;
}

abstract final class DsfTheme {
  static final light = ThemeData(
    useMaterial3: true,
    colorScheme:
        ColorScheme.fromSeed(
          seedColor: DsfColors.primary,
          surface: DsfColors.surface,
        ).copyWith(
          primary: DsfColors.primary,
          onPrimary: Colors.white,
          onSurface: DsfColors.text,
        ),
    scaffoldBackgroundColor: DsfColors.background,
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: CupertinoPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
      },
    ),
    dividerColor: DsfColors.border,
    appBarTheme: const AppBarTheme(
      backgroundColor: DsfColors.primary,
      foregroundColor: Colors.white,
      elevation: 0,
      titleTextStyle: TextStyle(
        color: Colors.white,
        fontSize: DsfTypography.title,
        fontWeight: FontWeight.w600,
      ),
    ),
    cardTheme: CardThemeData(
      color: DsfColors.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(DsfRadii.card),
        side: const BorderSide(color: DsfColors.border),
      ),
    ),
    textTheme: const TextTheme(
      bodySmall: TextStyle(fontSize: DsfTypography.caption),
      bodyMedium: TextStyle(
        color: DsfColors.text,
        fontSize: DsfTypography.label,
      ),
      bodyLarge: TextStyle(color: DsfColors.text, fontSize: DsfTypography.body),
      titleMedium: TextStyle(
        color: DsfColors.text,
        fontSize: DsfTypography.body,
      ),
      titleLarge: TextStyle(fontSize: DsfTypography.title),
      labelSmall: TextStyle(fontSize: DsfTypography.smallLabel),
      labelMedium: TextStyle(fontSize: DsfTypography.caption),
      labelLarge: TextStyle(fontSize: DsfTypography.label),
    ),
  );
}
