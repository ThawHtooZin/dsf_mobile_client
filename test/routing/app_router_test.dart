import 'package:dsf_mobile_client/app/dsf_app.dart';
import 'package:dsf_mobile_client/features/auth/auth_dependencies.dart';
import 'package:dsf_mobile_client/features/auth/domain/entities/auth_user.dart';
import 'package:dsf_mobile_client/features/ecommerce/ecommerce_dependencies.dart';
import 'package:dsf_mobile_client/routing/app_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../features/ecommerce/ecommerce_test_support.dart';

void main() {
  test('all mobile Training routes resolve with collection context', () {
    final container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
      ],
    );
    addTearDown(container.dispose);
    final router = container.read(appRouterProvider);

    expect(router.namedLocation('training-tot'), '/training/tot');
    expect(
      router.namedLocation('training-student-videos'),
      '/training/student-videos',
    );
    expect(
      router.namedLocation(
        'training-student-course',
        pathParameters: {'courseId': '12'},
        queryParameters: {'section': 'middle'},
      ),
      '/training/student-videos/12?section=middle',
    );
    expect(
      router.namedLocation(
        'training-student-lesson',
        pathParameters: {'courseId': '12', 'lessonId': '31'},
        queryParameters: {'section': 'high'},
      ),
      '/training/student-videos/12/lessons/31?section=high',
    );
    expect(
      router.namedLocation('training-teacher-videos'),
      '/training/teacher-videos',
    );
    expect(
      router.namedLocation(
        'training-teacher-course',
        pathParameters: {'courseId': '24'},
      ),
      '/training/teacher-videos/24',
    );
    expect(
      router.namedLocation(
        'training-teacher-lesson',
        pathParameters: {'courseId': '24', 'lessonId': '65'},
      ),
      '/training/teacher-videos/24/lessons/65',
    );
  });

  testWidgets('guest Cart destination is restored after existing sign-in', (
    tester,
  ) async {
    final commerceRepository = FakeEcommerceRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(
            FakeAuthRepository(
              loginUser: const AuthUser(
                id: 1,
                name: 'Aung Aung',
                email: 'member@example.com',
              ),
            ),
          ),
          ecommerceRepositoryProvider.overrideWithValue(commerceRepository),
        ],
        child: const DsfApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('landing-continue')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('home-more-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('more-item-shop-cart')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('sign-in-email-field')), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('sign-in-email-field')),
      'member@example.com',
    );
    await tester.enterText(
      find.byKey(const ValueKey('sign-in-password-field')),
      'password123',
    );
    await tester.tap(find.byKey(const ValueKey('sign-in-submit-button')));
    await tester.pumpAndSettle();

    expect(find.text('Cart'), findsOneWidget);
    expect(find.text('Your cart is empty'), findsOneWidget);
  });
}
