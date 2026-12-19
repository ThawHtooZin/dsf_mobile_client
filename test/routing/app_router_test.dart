import 'package:dhamma_school_foundation/core/localization/translations.dart';
import 'package:dhamma_school_foundation/app/dsf_app.dart';
import 'package:dhamma_school_foundation/features/auth/auth_dependencies.dart';
import 'package:dhamma_school_foundation/features/auth/domain/entities/auth_user.dart';
import 'package:dhamma_school_foundation/features/auth/presentation/pages/sign_in_page.dart';
import 'package:dhamma_school_foundation/features/ecommerce/ecommerce_dependencies.dart';
import 'package:dhamma_school_foundation/features/ecommerce/presentation/pages/payment_page.dart';
import 'package:dhamma_school_foundation/features/notifications/domain/entities/notification_models.dart';
import 'package:dhamma_school_foundation/features/notifications/domain/repositories/notification_repository.dart';
import 'package:dhamma_school_foundation/features/notifications/notification_dependencies.dart';
import 'package:dhamma_school_foundation/features/public_content/domain/entities/public_content_models.dart';
import 'package:dhamma_school_foundation/features/public_content/domain/failures/public_content_failure.dart';
import 'package:dhamma_school_foundation/features/public_content/public_content_dependencies.dart';
import 'package:dhamma_school_foundation/features/school_registration/presentation/pages/school_registration_page.dart';
import 'package:dhamma_school_foundation/routing/app_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../features/ecommerce/ecommerce_test_support.dart';
import '../features/public_content/training_test_support.dart';

void main() {
  testWidgets('school registration requires sign-in even for direct links', (
    tester,
  ) async {
    final container = ProviderContainer(
      overrides: [
        notificationRepositoryProvider.overrideWithValue(_EmptyNotifications()),
        authRepositoryProvider.overrideWithValue(
          FakeAuthRepository(
            loginUser: const AuthUser(
              id: 1,
              name: 'Aung Aung',
              email: 'member@example.com',
            ),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const DsfApp()),
    );
    await tester.pumpAndSettle();
    container.read(appRouterProvider).go('/training/school-registration');
    await tester.pumpAndSettle();
    expect(find.byType(SignInPage), findsOneWidget);
    expect(find.byType(SchoolRegistrationPage), findsNothing);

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
    expect(find.byType(SchoolRegistrationPage), findsOneWidget);
  });

  testWidgets('a missing announcement shows the error without retrying', (
    tester,
  ) async {
    final repository = _MissingAnnouncementRepository();
    final container = ProviderContainer(
      overrides: [
        notificationRepositoryProvider.overrideWithValue(_EmptyNotifications()),
        authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
        publicContentRepositoryProvider.overrideWithValue(repository),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const DsfApp()),
    );
    await tester.pumpAndSettle();
    container.read(appRouterProvider).go('/announcements/999');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump();

    expect(find.text(tr('Announcement not found')), findsOneWidget);
    expect(repository.requests, 1);
  });

  testWidgets('malformed record routes show the recoverable error screen', (
    tester,
  ) async {
    final container = ProviderContainer(
      overrides: [
        notificationRepositoryProvider.overrideWithValue(_EmptyNotifications()),
        authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const DsfApp()),
    );
    await tester.pumpAndSettle();
    final router = container.read(appRouterProvider);

    for (final path in [
      '/activities/not-a-number',
      '/announcements/0',
      '/shop/items/x',
      '/training/teacher-videos/1/lessons/-2',
      '/orders/oops',
      '/payment/invalid',
    ]) {
      router.go(path);
      await tester.pumpAndSettle();
      expect(find.text(tr('Back to Home')), findsOneWidget, reason: path);
      expect(tester.takeException(), isNull, reason: path);
    }
  });

  testWidgets('an unpaid order can reopen its payment screen', (tester) async {
    final container = ProviderContainer(
      overrides: [
        notificationRepositoryProvider.overrideWithValue(_EmptyNotifications()),
        authRepositoryProvider.overrideWithValue(
          FakeAuthRepository(
            user: const AuthUser(
              id: 1,
              name: 'Test',
              email: 'test@example.com',
            ),
          ),
        ),
        ecommerceRepositoryProvider.overrideWithValue(
          FakeEcommerceRepository(),
        ),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const DsfApp()),
    );
    await tester.pumpAndSettle();
    final router = container.read(appRouterProvider);
    router.go('/orders/13');
    await tester.pumpAndSettle();
    final paymentAction = find.text(tr('Submit Payment Slip'));
    await tester.scrollUntilVisible(paymentAction, 250);
    await tester.tap(paymentAction);
    await tester.pumpAndSettle();

    expect(tester.widget<PaymentPage>(find.byType(PaymentPage)).orderId, 13);
    expect(find.text(tr('Payment methods')), findsOneWidget);
  });

  test('all mobile Training routes resolve with collection context', () {
    final container = ProviderContainer(
      overrides: [
        notificationRepositoryProvider.overrideWithValue(_EmptyNotifications()),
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
          notificationRepositoryProvider.overrideWithValue(
            _EmptyNotifications(),
          ),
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

    ProviderScope.containerOf(
      tester.element(find.byType(DsfApp)),
      listen: false,
    ).read(appRouterProvider).go('/cart');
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

    expect(find.text(tr('Cart')), findsOneWidget);
    expect(find.text(tr('Your cart is empty')), findsOneWidget);
  });
}

class _MissingAnnouncementRepository extends FakeTrainingRepository {
  int requests = 0;

  @override
  Future<Announcement> getAnnouncement(int id) async {
    requests++;
    throw const PublicContentNotFoundFailure();
  }
}

class _EmptyNotifications implements NotificationRepository {
  @override
  Future<NoticePage> list(int page) async => NoticePage(const [], page, page);

  @override
  Future<DateTime> markRead(String id) async => DateTime(2026);
}
