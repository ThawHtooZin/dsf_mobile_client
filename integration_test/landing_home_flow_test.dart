import 'package:dhamma_school_foundation/app/dsf_app.dart';
import 'package:dhamma_school_foundation/features/auth/auth_dependencies.dart';
import 'package:dhamma_school_foundation/features/auth/domain/entities/auth_user.dart';
import 'package:dhamma_school_foundation/features/auth/domain/repositories/auth_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Landing, Home, and More work offline and preserve Home state', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(_GuestAuthRepository()),
        ],
        child: const DsfApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('landing-organization')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('landing-continue')));
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel('DSF Home hero image'), findsOneWidget);
    final homeScroll = find.byKey(const ValueKey('home-content-scroll'));
    await tester.drag(homeScroll, const Offset(0, -420));
    await tester.pumpAndSettle();

    final sectionTop = tester
        .getTopLeft(find.byKey(const ValueKey('home-section-activities')))
        .dy;

    await tester.tap(find.byKey(const ValueKey('home-more-button')));
    await tester.pumpAndSettle();
    expect(find.text('LEARN'), findsOneWidget);
    expect(find.text('ABOUT DSF'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('more-back-button')));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('home-bottom-navigation')),
      findsOneWidget,
    );
    expect(
      tester
          .getTopLeft(find.byKey(const ValueKey('home-section-activities')))
          .dy,
      closeTo(sectionTop, 0.1),
    );

    await tester.tap(find.byKey(const ValueKey('home-more-button')));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('home-bottom-navigation')),
      findsOneWidget,
    );
  });
}

class _GuestAuthRepository implements AuthRepository {
  @override
  Future<AuthUser?> getCurrentUser() async => null;

  @override
  Future<AuthUser> login({required String email, required String password}) {
    throw UnimplementedError();
  }

  @override
  Future<AuthUser> register({
    required String name,
    required String email,
    required String code,
    required String password,
    required String passwordConfirmation,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<void> logout() async {}
}
