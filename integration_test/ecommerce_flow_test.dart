import 'dart:convert';
import 'dart:typed_data';

import 'package:dhamma_school_foundation/app/dsf_app.dart';
import 'package:dhamma_school_foundation/core/localization/locale_provider.dart';
import 'package:dhamma_school_foundation/features/auth/auth_dependencies.dart';
import 'package:dhamma_school_foundation/features/auth/domain/entities/auth_user.dart';
import 'package:dhamma_school_foundation/features/ecommerce/ecommerce_dependencies.dart';
import 'package:dhamma_school_foundation/features/ecommerce/presentation/widgets/payment_slip_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import '../test/features/ecommerce/ecommerce_test_support.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('customer completes the API-backed ecommerce journey', (
    tester,
  ) async {
    final repository = FakeEcommerceRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          initialLanguageProvider.overrideWithValue(const Locale('en')),
          authRepositoryProvider.overrideWithValue(
            FakeAuthRepository(
              user: const AuthUser(
                id: 1,
                name: 'Aung Aung',
                email: 'member@example.com',
              ),
            ),
          ),
          ecommerceRepositoryProvider.overrideWithValue(repository),
          paymentSlipPickerProvider.overrideWithValue(
            FakePaymentSlipPicker(
              SelectedPaymentSlip(
                bytes: Uint8List.fromList(
                  base64Decode(
                    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR4nGNgYGD4DwABBAEAX+XDSwAAAABJRU5ErkJggg==',
                  ),
                ),
                fileName: 'payment.png',
              ),
            ),
          ),
        ],
        child: const DsfApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('landing-continue')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('home-nav-shop')).hitTestable());
    await tester.pumpAndSettle();

    await tester.tap(find.text(testShopItem.name));
    await tester.pumpAndSettle();
    expect(find.text('Item Detail'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -600));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add to Cart'));
    await tester.pumpAndSettle();
    expect(repository.addedItemId, testShopItem.id);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Open Cart'));
    await tester.pumpAndSettle();
    expect(find.text('Your cart is empty'), findsNothing);
    await tester.tap(find.text('Continue to Checkout'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('checkout-delivery_name')),
      'Aung Aung',
    );
    await tester.enterText(
      find.byKey(const ValueKey('checkout-phone')),
      '09123456789',
    );
    await tester.enterText(
      find.byKey(const ValueKey('checkout-township')),
      'Sanchaung',
    );
    await tester.enterText(
      find.byKey(const ValueKey('checkout-address')),
      '12 Main Street',
    );
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, -500));
    await tester.pumpAndSettle();
    final submitOrder = find.textContaining('Submit Order');
    await tester.ensureVisible(submitOrder);
    await tester.tap(submitOrder);
    await tester.pumpAndSettle();

    expect(repository.checkoutCalls, 1);
    expect(repository.delivery?['delivery_name'], 'Aung Aung');
    expect(find.text('KPay Payment'), findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(0, -500));
    await tester.pumpAndSettle();
    final chooseSlip = find.text('Choose Slip Image (JPG, PNG, up to 5 MB)');
    await tester.ensureVisible(chooseSlip);
    await tester.tap(chooseSlip);
    await tester.pumpAndSettle();
    final submitPayment = find.widgetWithText(
      FilledButton,
      'Submit Payment Slip',
    );
    await tester.drag(find.byType(ListView), const Offset(0, -500));
    await tester.pumpAndSettle();
    await tester.ensureVisible(submitPayment);
    await tester.tap(submitPayment);
    await tester.pumpAndSettle();

    expect(repository.paymentSubmissionCalls, 1);
    expect(find.byKey(const ValueKey('shop-search-field')), findsOneWidget);
    await tester.tap(find.text('+1 order'));
    await tester.pumpAndSettle();
    expect(find.text('Order Detail'), findsOneWidget);
    expect(find.text('Payment Submitted'), findsOneWidget);
  });
}
