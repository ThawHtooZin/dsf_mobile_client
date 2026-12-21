import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:dhamma_school_foundation/core/localization/translations.dart';
import 'package:dhamma_school_foundation/core/theme/dsf_theme.dart';
import 'package:dhamma_school_foundation/features/auth/auth_dependencies.dart';
import 'package:dhamma_school_foundation/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:dhamma_school_foundation/features/auth/domain/failures/auth_failure.dart';
import 'package:dhamma_school_foundation/features/auth/presentation/pages/forgot_password_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  testWidgets('reset uses a six-digit code and returns to it when expired', (
    tester,
  ) async {
    final previousLocale = TranslationRuntime.locale;
    TranslationRuntime.locale = const Locale('en');
    addTearDown(() => TranslationRuntime.locale = previousLocale);
    final source = _FakeResetSource();
    final router = GoRouter(
      initialLocation: '/sign-in',
      routes: [
        GoRoute(
          path: '/sign-in',
          builder: (_, _) => const Scaffold(body: Text('Sign-in destination')),
        ),
        GoRoute(
          path: '/forgot-password',
          builder: (_, _) => const ForgotPasswordPage(),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [authRemoteDataSourceProvider.overrideWithValue(source)],
        child: MaterialApp.router(theme: DsfTheme.light, routerConfig: router),
      ),
    );
    router.push('/forgot-password');
    await tester.pumpAndSettle();

    expect(find.text('Forgot Password?'), findsOneWidget);
    await tester.tap(find.text('Send code'));
    await tester.pumpAndSettle();
    expect(source.email, isNull);

    await tester.enterText(find.byType(TextFormField), 'member@example.com');
    await tester.tap(find.text('Send code'));
    await tester.pumpAndSettle();
    expect(source.email, 'member@example.com');
    expect(find.text('Check your email'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '123');
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Enter the 6-digit code.'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '111111');
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Set new password'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Check your email'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Set new password'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).first, 'password123');
    await tester.enterText(find.byType(TextFormField).last, 'password123');
    await tester.ensureVisible(find.text('Reset password'));
    await tester.tap(find.text('Reset password'));
    await tester.pumpAndSettle();
    expect(find.text('The code is invalid or expired.'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '123456');
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Reset password').last);
    await tester.tap(find.text('Reset password').last);
    await tester.pumpAndSettle();
    expect(source.code, '123456');
    expect(source.password, 'password123');
    expect(find.text('Your password has been reset.'), findsOneWidget);
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();
    expect(find.text('Sign-in destination'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}

class _FakeResetSource extends AuthRemoteDataSource {
  _FakeResetSource() : super(dio: Dio(), cookieJar: CookieJar());

  String? email;
  String? code;
  String? password;

  @override
  Future<void> requestPasswordReset({
    required String email,
    required String locale,
  }) async {
    this.email = email;
  }

  @override
  Future<void> resetPassword({
    required String email,
    required String code,
    required String password,
    required String confirmation,
  }) async {
    if (code == '111111') {
      throw const AuthFailure(
        message: 'The code is invalid or expired.',
        statusCode: 422,
        fieldErrors: {
          'code': ['The code is invalid or expired.'],
        },
      );
    }
    this.code = code;
    this.password = password;
  }
}
