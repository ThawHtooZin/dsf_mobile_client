import 'package:dhamma_school_foundation/core/localization/translations.dart';
import 'dart:async';

import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:dhamma_school_foundation/features/auth/data/datasources/auth_remote_data_source.dart';

import 'package:dhamma_school_foundation/app/dsf_app.dart';
import 'package:dhamma_school_foundation/features/auth/domain/entities/auth_user.dart';
import 'package:dhamma_school_foundation/features/auth/domain/failures/auth_failure.dart';
import 'package:dhamma_school_foundation/features/auth/domain/repositories/auth_repository.dart';
import 'package:dhamma_school_foundation/features/auth/auth_dependencies.dart';
import 'package:dhamma_school_foundation/features/auth/presentation/providers/auth_state_provider.dart';
import 'package:dhamma_school_foundation/features/more/presentation/pages/more_page.dart';
import 'package:dhamma_school_foundation/features/ecommerce/ecommerce_dependencies.dart';
import 'package:dhamma_school_foundation/features/public_content/public_content_dependencies.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../ecommerce/ecommerce_test_support.dart';
import '../public_content/training_test_support.dart';

void main() {
  testWidgets('manual login enables sign out from More', (tester) async {
    final repository = _FakeAuthRepository();
    await _pumpApp(tester, repository);
    await _openSignIn(tester);

    await tester.enterText(
      find.byKey(const ValueKey('sign-in-email-field')),
      'member@example.com',
    );
    await tester.enterText(
      find.byKey(const ValueKey('sign-in-password-field')),
      'password123',
    );
    await tester.tap(find.byKey(const ValueKey('sign-in-submit-button')));
    await _pumpTransitions(tester);

    expect(repository.loginEmail, 'member@example.com');
    expect(repository.loginPassword, 'password123');
    _expectSignedIn(tester);
    expect(find.text(tr('You’re signed in.')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('more-sign-out-button')));
    await _pumpTransitions(tester);

    expect(find.byKey(const ValueKey('more-sign-out-button')), findsNothing);
    expect(_currentUser(tester), isNull);
    expect(find.text(tr('You’re signed out.')), findsOneWidget);
  });

  testWidgets('registration sends the confirmed password and authenticates', (
    tester,
  ) async {
    final repository = _FakeAuthRepository();
    await _pumpApp(tester, repository);
    await _openRegister(tester);

    await tester.enterText(
      find.byKey(const ValueKey('register-name-field')),
      'Thiri',
    );
    await tester.enterText(
      find.byKey(const ValueKey('register-email-field')),
      'thiri@example.com',
    );
    await tester.enterText(
      find.byKey(const ValueKey('register-password-field')),
      'password123',
    );
    await tester.enterText(
      find.byKey(const ValueKey('register-confirm-password-field')),
      'password123',
    );
    await tester.ensureVisible(
      find.byKey(const ValueKey('register-send-code-button')),
    );
    await tester.tap(find.byKey(const ValueKey('register-send-code-button')));
    await _pumpTransitions(tester);
    expect(repository.registerEmail, isNull);
    await tester.enterText(find.byType(TextField), '123456');
    await tester.ensureVisible(
      find.byKey(const ValueKey('register-submit-button')),
    );
    await tester.tap(find.byKey(const ValueKey('register-submit-button')));
    await _pumpTransitions(tester);

    expect(repository.registerName, 'Thiri');
    expect(repository.registerEmail, 'thiri@example.com');
    expect(repository.registerCode, '123456');
    expect(repository.registerPassword, 'password123');
    expect(repository.registerPasswordConfirmation, 'password123');
    expect(
      find.text(tr('Your account is ready and you’re signed in.')),
      findsOneWidget,
    );
    await tester.tap(find.widgetWithText(FilledButton, tr('Done')));
    await _pumpTransitions(tester);
    _expectSignedIn(tester);
  });

  testWidgets('registration displays backend field validation errors', (
    tester,
  ) async {
    final repository = _FakeAuthRepository()
      ..registerFailure = AuthFailure(
        message: 'The email has already been taken.',
        statusCode: 422,
        fieldErrors: {
          'email': ['The email has already been taken.'],
        },
      );
    await _pumpApp(tester, repository);
    await _openRegister(tester);

    await tester.enterText(
      find.byKey(const ValueKey('register-name-field')),
      'Thiri',
    );
    await tester.enterText(
      find.byKey(const ValueKey('register-email-field')),
      'thiri@example.com',
    );
    await tester.enterText(
      find.byKey(const ValueKey('register-password-field')),
      'password123',
    );
    await tester.enterText(
      find.byKey(const ValueKey('register-confirm-password-field')),
      'password123',
    );
    await tester.ensureVisible(
      find.byKey(const ValueKey('register-send-code-button')),
    );
    await tester.tap(find.byKey(const ValueKey('register-send-code-button')));
    await _pumpTransitions(tester);
    expect(repository.registerEmail, isNull);
    await tester.enterText(find.byType(TextField), '123456');
    await tester.ensureVisible(
      find.byKey(const ValueKey('register-submit-button')),
    );
    await tester.tap(find.byKey(const ValueKey('register-submit-button')));
    await _pumpTransitions(tester);

    expect(
      find.text(TranslationRuntime.messages.emailAlreadyRegistered),
      findsOneWidget,
    );
    expect(find.text('Aung Aung'), findsNothing);
    expect(find.text(tr('Create Account')), findsWidgets);
  });

  testWidgets('login displays authentication errors without entering More', (
    tester,
  ) async {
    final repository = _FakeAuthRepository()
      ..loginFailure = const AuthFailure(
        message: 'These credentials do not match our records.',
        statusCode: 422,
      );
    await _pumpApp(tester, repository);
    await _openSignIn(tester);

    await tester.enterText(
      find.byKey(const ValueKey('sign-in-email-field')),
      'member@example.com',
    );
    await tester.enterText(
      find.byKey(const ValueKey('sign-in-password-field')),
      'wrong-password',
    );
    await tester.tap(find.byKey(const ValueKey('sign-in-submit-button')));
    await _pumpTransitions(tester);

    expect(
      find.text('These credentials do not match our records.'),
      findsOneWidget,
    );
    expect(find.text('Aung Aung'), findsNothing);
  });

  testWidgets('login disables duplicate submission while the API is pending', (
    tester,
  ) async {
    final repository = _FakeAuthRepository()
      ..loginCompleter = Completer<AuthUser>();
    await _pumpApp(tester, repository);
    await _openSignIn(tester);

    await tester.enterText(
      find.byKey(const ValueKey('sign-in-email-field')),
      'member@example.com',
    );
    await tester.enterText(
      find.byKey(const ValueKey('sign-in-password-field')),
      'password123',
    );
    await tester.tap(find.byKey(const ValueKey('sign-in-submit-button')));
    await tester.pump();

    final button = tester.widget<ElevatedButton>(
      find.byKey(const ValueKey('sign-in-submit-button')),
    );
    expect(button.onPressed, isNull);
    expect(repository.loginCalls, 1);

    repository.loginCompleter!.complete(repository.user);
    await _pumpTransitions(tester);
    _expectSignedIn(tester);
  });
}

Future<void> _pumpApp(
  WidgetTester tester,
  _FakeAuthRepository repository,
) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(repository),
        authRemoteDataSourceProvider.overrideWithValue(
          _FakeRegistrationSource(),
        ),
        ecommerceRepositoryProvider.overrideWithValue(
          FakeEcommerceRepository(),
        ),
        publicContentRepositoryProvider.overrideWithValue(
          FakeTrainingRepository(),
        ),
      ],
      child: const DsfApp(),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(seconds: 4));
  await tester.tap(find.byKey(const ValueKey('landing-continue')));
  await _pumpTransitions(tester);
  await tester.tap(find.byKey(const ValueKey('home-more-button')));
  await _pumpTransitions(tester);
}

// The home carousel keeps animating, so wait for route transitions explicitly.
Future<void> _pumpTransitions(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump(const Duration(milliseconds: 400));
}

AuthUser? _currentUser(WidgetTester tester) {
  final container = ProviderScope.containerOf(
    tester.element(find.byType(MorePage)),
    listen: false,
  );
  return container.read(authStateProvider).asData?.value;
}

void _expectSignedIn(WidgetTester tester) {
  expect(_currentUser(tester)?.name, 'Aung Aung');
  expect(find.byKey(const ValueKey('more-sign-out-button')), findsOneWidget);
}

Future<void> _openSignIn(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey('guest-sign-in-button')));
  await _pumpTransitions(tester);
}

Future<void> _openRegister(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey('guest-register-button')));
  await _pumpTransitions(tester);
}

class _FakeAuthRepository implements AuthRepository {
  final user = const AuthUser(
    id: 1,
    name: 'Aung Aung',
    email: 'member@example.com',
  );

  String? loginEmail;
  String? loginPassword;
  String? registerName;
  String? registerEmail;
  String? registerCode;
  String? registerPassword;
  String? registerPasswordConfirmation;
  int loginCalls = 0;
  AuthFailure? loginFailure;
  AuthFailure? registerFailure;
  Completer<AuthUser>? loginCompleter;

  @override
  Future<AuthUser?> getCurrentUser() async => null;

  @override
  Future<AuthUser> login({required String email, required String password}) {
    loginCalls++;
    loginEmail = email;
    loginPassword = password;
    if (loginFailure case final failure?) {
      return Future.error(failure);
    }
    return loginCompleter?.future ?? Future.value(user);
  }

  @override
  Future<AuthUser> register({
    required String name,
    required String email,
    required String code,
    required String password,
    required String passwordConfirmation,
  }) {
    registerName = name;
    registerEmail = email;
    registerCode = code;
    registerPassword = password;
    registerPasswordConfirmation = passwordConfirmation;
    if (registerFailure case final failure?) {
      return Future.error(failure);
    }
    return Future.value(user);
  }

  @override
  Future<void> logout() async {}
}

class _FakeRegistrationSource extends AuthRemoteDataSource {
  _FakeRegistrationSource() : super(dio: Dio(), cookieJar: CookieJar());

  @override
  Future<void> requestRegistrationCode({
    required String email,
    required String locale,
  }) async {}
}
