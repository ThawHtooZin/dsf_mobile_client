import 'package:dhamma_school_foundation/core/localization/translations.dart';
import 'package:dhamma_school_foundation/core/theme/dsf_theme.dart';
import 'package:dhamma_school_foundation/features/auth/auth_dependencies.dart';
import 'package:dhamma_school_foundation/features/auth/data/google_sign_in_service.dart';
import 'package:dhamma_school_foundation/features/auth/presentation/pages/sign_in_page.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_sign_in/google_sign_in.dart';

void main() {
  testWidgets('Google cancellation leaves visible feedback', (tester) async {
    final previousLocale = TranslationRuntime.locale;
    final previousPlatform = debugDefaultTargetPlatformOverride;
    TranslationRuntime.locale = const Locale('en');
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() {
      TranslationRuntime.locale = previousLocale;
      debugDefaultTargetPlatformOverride = previousPlatform;
    });

    final router = GoRouter(
      routes: [GoRoute(path: '/', builder: (_, _) => const SignInPage())],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          googleSignInServiceProvider.overrideWithValue(
            const _CancelledGoogleSignIn(),
          ),
        ],
        child: MaterialApp.router(theme: DsfTheme.light, routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
    final button = find.text('Continue with Google');
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(
      find.text('Google sign-in did not finish. Please try again.'),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox.shrink());
    debugDefaultTargetPlatformOverride = previousPlatform;
  });
}

class _CancelledGoogleSignIn extends GoogleSignInService {
  const _CancelledGoogleSignIn();

  @override
  Future<String> requestIdToken() async {
    throw GoogleSignInException(code: GoogleSignInExceptionCode.canceled);
  }
}
