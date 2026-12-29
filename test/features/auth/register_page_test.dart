import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:dhamma_school_foundation/core/localization/translations.dart';
import 'package:dhamma_school_foundation/core/theme/dsf_theme.dart';
import 'package:dhamma_school_foundation/features/auth/auth_dependencies.dart';
import 'package:dhamma_school_foundation/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:dhamma_school_foundation/features/auth/domain/entities/auth_user.dart';
import 'package:dhamma_school_foundation/features/auth/domain/failures/auth_failure.dart';
import 'package:dhamma_school_foundation/features/auth/domain/repositories/auth_repository.dart';
import 'package:dhamma_school_foundation/features/auth/presentation/pages/register_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  testWidgets('registration requires a valid email code before signing in', (
    tester,
  ) async {
    final previousLocale = TranslationRuntime.locale;
    TranslationRuntime.locale = const Locale('en');
    addTearDown(() => TranslationRuntime.locale = previousLocale);
    final source = _RegistrationSource();
    final repository = _RegistrationRepository();
    final router = GoRouter(
      initialLocation: '/register',
      routes: [
        GoRoute(path: '/register', builder: (_, _) => const RegisterPage()),
        GoRoute(
          path: '/more',
          builder: (_, _) => const Scaffold(body: Text('Signed in')),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRemoteDataSourceProvider.overrideWithValue(source),
          authRepositoryProvider.overrideWithValue(repository),
        ],
        child: MaterialApp.router(theme: DsfTheme.light, routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    Future<void> tapKey(String key) async {
      final target = find.byKey(ValueKey(key));
      await tester.ensureVisible(target);
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    await tapKey('register-send-code-button');
    expect(source.email, isNull);
    await tester.enterText(
      find.byKey(const ValueKey('register-name-field')),
      'Thiri',
    );
    await tester.enterText(
      find.byKey(const ValueKey('register-email-field')),
      'thiri@gmail.com',
    );
    await tester.enterText(
      find.byKey(const ValueKey('register-password-field')),
      'password123',
    );
    await tester.enterText(
      find.byKey(const ValueKey('register-confirm-password-field')),
      'password123',
    );
    await tapKey('register-send-code-button');
    expect(source.email, 'thiri@gmail.com');
    expect(repository.code, isNull);
    expect(find.text('Check your email'), findsOneWidget);

    await tapKey('register-submit-button');
    expect(find.text('Enter the 6-digit code.'), findsNWidgets(2));
    await tester.enterText(find.byType(TextField), '111111');
    await tapKey('register-submit-button');
    expect(find.text('The code is invalid or expired.'), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);

    await tester.enterText(find.byType(TextField), '123456');
    await tapKey('register-submit-button');
    expect(repository.code, '123456');
    expect(repository.email, 'thiri@gmail.com');
    expect(find.text('Registration successful.'), findsOneWidget);
    expect(
      find.text('Your account is ready and you’re signed in.'),
      findsOneWidget,
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Done'));
    await tester.pumpAndSettle();
    expect(find.text('Signed in'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}

class _RegistrationSource extends AuthRemoteDataSource {
  _RegistrationSource() : super(dio: Dio(), cookieJar: CookieJar());

  String? email;

  @override
  Future<void> requestRegistrationCode({
    required String email,
    required String locale,
  }) async {
    this.email = email;
  }
}

class _RegistrationRepository implements AuthRepository {
  String? email;
  String? code;

  @override
  Future<AuthUser?> getCurrentUser() async => null;

  @override
  Future<AuthUser> register({
    required String name,
    required String email,
    required String code,
    required String password,
    required String passwordConfirmation,
  }) async {
    if (code != '123456') {
      throw const AuthFailure(
        message: 'The code is invalid or expired.',
        statusCode: 422,
        fieldErrors: {
          'code': ['The code is invalid or expired.'],
        },
      );
    }
    this.email = email;
    this.code = code;
    return AuthUser(id: 1, name: name, email: email);
  }

  @override
  Future<AuthUser> login({required String email, required String password}) =>
      throw UnimplementedError();

  @override
  Future<void> logout() async {}
}
