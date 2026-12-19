import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:dhamma_school_foundation/features/auth/domain/entities/auth_user.dart';
import 'package:dhamma_school_foundation/features/auth/presentation/providers/auth_state_provider.dart';
import 'package:dhamma_school_foundation/features/donations/donation_dependencies.dart';
import 'package:dhamma_school_foundation/features/donations/domain/entities/donation_models.dart';
import 'package:dhamma_school_foundation/features/donations/domain/repositories/donation_repository.dart';
import 'package:dhamma_school_foundation/features/donations/presentation/pages/donate_page.dart';
import 'package:dhamma_school_foundation/features/donations/presentation/providers/donation_provider.dart';

class GuestAuth extends AuthStateController {
  @override
  Future<AuthUser?> build() async => null;
}

class MemberAuth extends AuthStateController {
  @override
  Future<AuthUser?> build() async =>
      const AuthUser(id: 1, name: 'Donor', email: 'donor@example.com');
}

class PageDonations implements DonationRepository {
  @override
  Future<List<DonationMethod>> methods() async => const [
    DonationMethod(id: 1, name: 'KBZPay', available: true, phone: '0912345678'),
  ];
  @override
  Future<DonationReceipt> submit(DonationDraft draft) async =>
      DonationReceipt(42, 'pending', DateTime(2026));
}

void main() {
  testWidgets('guest sees payment details and sign-in on a narrow screen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authStateProvider.overrideWith(GuestAuth.new),
          donationRepositoryProvider.overrideWithValue(PageDonations()),
        ],
        child: const MaterialApp(home: DonatePage()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('KBZPay'), findsOneWidget);
    expect(find.text('0912345678'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('အကောင့်ဝင်၍ ဆက်ရန်'),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('အကောင့်ဝင်၍ ဆက်ရန်'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('validates, confirms and clears a completed donation', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authStateProvider.overrideWith(MemberAuth.new),
          donationRepositoryProvider.overrideWithValue(PageDonations()),
        ],
        child: const MaterialApp(home: DonatePage()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('EN'), findsNothing);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(DonatePage)),
    );
    final submit = find.text('လှူဒါန်းမှု တင်သွင်းရန်');
    await tester.scrollUntilVisible(
      submit,
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(submit);
    await tester.pumpAndSettle();
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(container.read(donationProvider).errors, isNotEmpty);
    container
        .read(donationProvider.notifier)
        .edit(
          amount: '1000',
          methodId: 1,
          slipBytes: File('assets/images/news_1.jpg').readAsBytesSync(),
          slipName: 'slip.jpg',
        );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      submit,
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(submit);
    await tester.pumpAndSettle();
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(
      find.text('ငွေပေးချေမှုကို စစ်ဆေးနေပါသည်။ အမှတ်စဉ် #42'),
      findsOneWidget,
    );
    await tester.tap(find.text('ပိတ်ရန်'));
    await tester.pumpAndSettle();
    expect(container.read(donationProvider).draft.amount, isEmpty);
    await tester.scrollUntilVisible(
      find.text('လှူဒါန်းငွေ (ကျပ်)'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    final amountField = find.widgetWithText(
      TextFormField,
      'လှူဒါန်းငွေ (ကျပ်)',
    );
    expect(tester.widget<TextFormField>(amountField).initialValue, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('guest sign-in preserves the donation destination', (
    tester,
  ) async {
    final router = GoRouter(
      initialLocation: '/donate',
      routes: [
        GoRoute(path: '/donate', builder: (_, _) => const DonatePage()),
        GoRoute(
          path: '/sign-in',
          builder: (_, state) =>
              Scaffold(body: Text(state.uri.queryParameters['next'] ?? '')),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authStateProvider.overrideWith(GuestAuth.new),
          donationRepositoryProvider.overrideWithValue(PageDonations()),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
    final signIn = find.text('အကောင့်ဝင်၍ ဆက်ရန်');
    await tester.scrollUntilVisible(
      signIn,
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(signIn);
    await tester.tap(signIn);
    await tester.pumpAndSettle();
    expect(find.text('/donate'), findsOneWidget);
  });
}
