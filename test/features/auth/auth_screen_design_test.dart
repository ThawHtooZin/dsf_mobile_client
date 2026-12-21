import 'package:dhamma_school_foundation/core/localization/translations.dart';
import 'package:dhamma_school_foundation/core/theme/dsf_theme.dart';
import 'package:dhamma_school_foundation/features/auth/presentation/pages/forgot_password_page.dart';
import 'package:dhamma_school_foundation/features/auth/presentation/pages/register_page.dart';
import 'package:dhamma_school_foundation/features/auth/presentation/pages/sign_in_page.dart';
import 'package:dhamma_school_foundation/features/auth/presentation/widgets/auth_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  testWidgets(
    'auth screens share the open green layout and preserve navigation',
    (tester) async {
      final previousLocale = TranslationRuntime.locale;
      TranslationRuntime.locale = const Locale('en');
      addTearDown(() => TranslationRuntime.locale = previousLocale);
      final router = GoRouter(
        initialLocation: '/sign-in?next=%2Fshop',
        routes: [
          GoRoute(path: '/sign-in', builder: (_, _) => const SignInPage()),
          GoRoute(path: '/register', builder: (_, _) => const RegisterPage()),
          GoRoute(
            path: '/forgot-password',
            builder: (_, _) => const ForgotPasswordPage(),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp.router(
            theme: DsfTheme.light,
            routerConfig: router,
          ),
        ),
      );
      await tester.pumpAndSettle();

      void expectOpenLayout() {
        expect(find.byType(AuthGradientScaffold), findsOneWidget);
        expect(
          tester.widget<AppBar>(find.byType(AppBar)).backgroundColor,
          Colors.transparent,
        );
        expect(find.byType(Card), findsNothing);
        expect(find.byType(AuthPrimaryButton), findsOneWidget);
      }

      expectOpenLayout();
      expect(find.byKey(const ValueKey('sign-in-email-field')), findsOneWidget);
      final register = find.byKey(const ValueKey('open-register-button'));
      await tester.ensureVisible(register);
      await tester.tap(register);
      await tester.pumpAndSettle();
      expectOpenLayout();
      expect(find.byKey(const ValueKey('register-name-field')), findsOneWidget);
      expect(
        router.routeInformationProvider.value.uri.queryParameters['next'],
        '/shop',
      );

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expectOpenLayout();
      await tester.tap(find.text('Forgot Password?'));
      await tester.pumpAndSettle();
      expectOpenLayout();
      expect(find.text('Forgot Password?'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}
