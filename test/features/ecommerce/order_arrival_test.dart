import 'dart:convert';

import 'package:dhamma_school_foundation/app/dsf_app.dart';
import 'package:dhamma_school_foundation/core/localization/locale_provider.dart';
import 'package:dhamma_school_foundation/features/auth/auth_dependencies.dart';
import 'package:dhamma_school_foundation/features/auth/domain/entities/auth_user.dart';
import 'package:dhamma_school_foundation/features/ecommerce/ecommerce_dependencies.dart';
import 'package:dhamma_school_foundation/features/ecommerce/presentation/pages/order_detail_page.dart';
import 'package:dhamma_school_foundation/features/ecommerce/presentation/providers/order_arrival_provider.dart';
import 'package:dhamma_school_foundation/features/ecommerce/presentation/widgets/order_arrival_button.dart';
import 'package:dhamma_school_foundation/features/ecommerce/presentation/widgets/payment_slip_picker.dart';
import 'package:dhamma_school_foundation/features/notifications/presentation/providers/notification_provider.dart';
import 'package:dhamma_school_foundation/features/public_content/public_content_dependencies.dart';
import 'package:dhamma_school_foundation/routing/app_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../public_content/training_test_support.dart';
import 'ecommerce_test_support.dart';

void main() {
  testWidgets('payment returns to Shop with a link to the submitted order', (
    tester,
  ) async {
    final repository = FakeEcommerceRepository();
    final container = ProviderContainer(
      overrides: [
        initialLanguageProvider.overrideWithValue(const Locale('en')),
        authRepositoryProvider.overrideWithValue(
          FakeAuthRepository(
            user: const AuthUser(
              id: 1,
              name: 'Test',
              email: 'test@example.com',
            ),
          ),
        ),
        ecommerceRepositoryProvider.overrideWithValue(repository),
        publicContentRepositoryProvider.overrideWithValue(
          FakeTrainingRepository(),
        ),
        notificationInboxProvider.overrideWith(_EmptyInbox.new),
        paymentSlipPickerProvider.overrideWithValue(
          FakePaymentSlipPicker(
            SelectedPaymentSlip(
              bytes: base64Decode(
                'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+jRZkAAAAASUVORK5CYII=',
              ),
              fileName: 'payment.png',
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
    container.read(appRouterProvider).go('/payment/13');
    await tester.pumpAndSettle();

    await tester.drag(find.byType(ListView), const Offset(0, -600));
    await tester.pumpAndSettle();
    final chooseSlip = find.text('Choose Slip Image (JPG, PNG, up to 5 MB)');
    await tester.ensureVisible(chooseSlip);
    await tester.tap(chooseSlip);
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, -600));
    await tester.pumpAndSettle();
    final submit = find.widgetWithText(FilledButton, 'Submit Payment Slip');
    await tester.ensureVisible(submit);
    await tester.pumpAndSettle();
    await tester.tap(submit);
    await tester.pumpAndSettle();

    expect(repository.paymentSubmissionCalls, 1);
    expect(find.byKey(const ValueKey('shop-search-field')), findsOneWidget);
    expect(find.text('+1 order'), findsOneWidget);
    await tester.tap(find.text('+1 order'));
    await tester.pumpAndSettle();
    expect(find.byType(OrderDetailPage), findsOneWidget);
    expect(find.text('Payment Submitted'), findsOneWidget);
    expect(container.read(orderArrivalProvider), isNull);
  });

  testWidgets('order pill waits three seconds then flies into the icon', (
    tester,
  ) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: Scaffold(
            appBar: AppBar(
              actions: [
                OrderArrivalButton(onOpenOrders: () {}, onOpenOrder: (_) {}),
              ],
            ),
          ),
        ),
      ),
    );
    container.read(orderArrivalProvider.notifier).show(13);
    await tester.pump();
    expect(find.text('+1 order'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    expect(find.text('+1 order'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('+1 order'), findsNothing);
    expect(container.read(orderArrivalProvider), isNull);
  });

  testWidgets('opening Orders dismisses the notice', (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    var opened = false;
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: Scaffold(
            appBar: AppBar(
              actions: [
                OrderArrivalButton(
                  onOpenOrders: () => opened = true,
                  onOpenOrder: (_) {},
                ),
              ],
            ),
          ),
        ),
      ),
    );
    container.read(orderArrivalProvider.notifier).show(13);
    await tester.pump();
    await tester.tap(find.byTooltip('Orders'));
    await tester.pump();
    expect(opened, isTrue);
    expect(find.text('+1 order'), findsNothing);
  });
}

class _EmptyInbox extends NotificationInboxController {
  @override
  NotificationInboxState build() => const NotificationInboxState();
}
