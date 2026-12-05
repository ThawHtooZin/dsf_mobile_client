import 'package:dsf_mobile_client/app/dsf_app.dart';
import 'package:dsf_mobile_client/features/auth/auth_dependencies.dart';
import 'package:dsf_mobile_client/features/auth/domain/entities/auth_user.dart';
import 'package:dsf_mobile_client/features/ecommerce/ecommerce_dependencies.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../features/ecommerce/ecommerce_test_support.dart';

void main() {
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
