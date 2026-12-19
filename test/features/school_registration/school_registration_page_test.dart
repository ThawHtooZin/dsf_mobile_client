import 'dart:convert';

import 'package:dhamma_school_foundation/core/localization/translations.dart';
import 'package:dhamma_school_foundation/features/school_registration/domain/entities/school_registration_draft.dart';
import 'package:dhamma_school_foundation/features/school_registration/domain/repositories/school_registration_repository.dart';
import 'package:dhamma_school_foundation/features/school_registration/presentation/pages/school_registration_page.dart';
import 'package:dhamma_school_foundation/features/school_registration/presentation/widgets/class_record_card.dart';
import 'package:dhamma_school_foundation/features/school_registration/presentation/providers/school_registration_provider.dart';
import 'package:dhamma_school_foundation/features/school_registration/school_registration_dependencies.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

class FakeRegistrationRepository implements SchoolRegistrationRepository {
  int calls = 0;
  @override
  Future<RegistrationReceipt> submit(SchoolRegistrationDraft draft) async {
    calls++;
    if (calls == 1) throw const RegistrationFailure(null, {});
    return RegistrationReceipt(12, DateTime(2026, 12, 15));
  }
}

void main() {
  testWidgets('footer advances numeric inputs before advancing the step', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetViewInsets);
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: SchoolRegistrationPage()),
      ),
    );
    final controller = container.read(schoolRegistrationProvider.notifier);
    for (final field in [
      'schoolName',
      'township',
      'stateRegion',
      'establishedYear',
    ]) {
      controller.update(field, 'Example');
    }
    await tester.pumpAndSettle();

    Finder input(String field) => find.descendant(
      of: find.byKey(ValueKey(field)),
      matching: find.byType(EditableText),
    );
    final next = find.text('ရှေ့သို့');
    final classCount = input('classCount');
    final studentCount = input('studentCount');
    await tester.tap(next);
    await tester.pumpAndSettle();
    expect(tester.widget<EditableText>(classCount).focusNode.hasFocus, isTrue);
    await tester.enterText(classCount, '2');
    await tester.pumpAndSettle();
    await tester.tap(next);
    await tester.pumpAndSettle();
    expect(
      tester.widget<EditableText>(studentCount).focusNode.hasFocus,
      isTrue,
    );
    expect(studentCount.hitTestable(), findsOneWidget);
    expect(container.read(schoolRegistrationProvider).step, 0);

    await tester.enterText(studentCount, '0');
    await tester.pumpAndSettle();
    await tester.tap(next);
    await tester.pumpAndSettle();
    expect(container.read(schoolRegistrationProvider).step, 1);

    controller.update('signatoryName', 'Example');
    controller.update('schoolAddress', 'Example');
    await tester.pumpAndSettle();
    await tester.tap(next);
    await tester.pumpAndSettle();
    final phone = input('phone');
    expect(tester.widget<EditableText>(phone).focusNode.hasFocus, isTrue);
    await tester.enterText(phone, '09123456789');
    await tester.pumpAndSettle();
    await tester.tap(next);
    await tester.pumpAndSettle();
    expect(find.text('ပုံရွေးချယ်ရန်').hitTestable(), findsOneWidget);
    expect(
      FocusManager.instance.primaryFocus,
      same(
        tester
            .widget<OutlinedButton>(
              find.ancestor(
                of: find.text('ပုံရွေးချယ်ရန်'),
                matching: find.byWidgetPredicate(
                  (widget) => widget is OutlinedButton,
                ),
              ),
            )
            .focusNode,
      ),
    );
    expect(next, findsOneWidget);
  });

  testWidgets('review retains the draft on failure and retries with a receipt', (
    tester,
  ) async {
    final repository = FakeRegistrationRepository();
    final container = ProviderContainer(
      overrides: [
        schoolRegistrationRepositoryProvider.overrideWithValue(repository),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: SchoolRegistrationPage()),
      ),
    );
    final controller = container.read(schoolRegistrationProvider.notifier);
    controller.next();
    await tester.pump();
    expect(container.read(schoolRegistrationProvider).errors, isNotEmpty);
    for (final field in [
      'schoolName',
      'township',
      'stateRegion',
      'establishedYear',
      'classCount',
      'studentCount',
    ]) {
      controller.update(
        field,
        {'classCount': '1', 'studentCount': '0'}[field] ?? 'Example',
      );
    }
    controller.next();
    for (final field in ['signatoryName', 'schoolAddress', 'phone']) {
      controller.update(field, 'Example');
    }
    controller.setSignature(
      base64Decode(
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+jRZkAAAAASUVORK5CYII=',
      ),
      'signature.png',
    );
    controller.next();
    controller.updateRow(1, 'className', 'Only class');
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('အတန်း 1 ဖယ်ရှားရန်'));
    await tester.pumpAndSettle();
    final secondRemoveButton = find.byTooltip('အတန်း 2 ဖယ်ရှားရန်');
    await tester.scrollUntilVisible(
      secondRemoveButton,
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(secondRemoveButton);
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.delete_outline), findsNothing);
    expect(
      container.read(schoolRegistrationProvider).draft.rows.single.className,
      'Only class',
    );
    controller.next();
    await tester.pump();
    expect(container.read(schoolRegistrationProvider).step, 3);
    final reviewLabel = tester.widget<Text>(find.text('ပညာသင်နှစ်'));
    expect(reviewLabel.style?.fontWeight, FontWeight.w900);
    expect(reviewLabel.style?.decoration, TextDecoration.underline);
    final key = container.read(schoolRegistrationProvider).draft.key;
    await controller.submit();
    await tester.pump();
    expect(container.read(schoolRegistrationProvider).uncertain, isTrue);
    expect(container.read(schoolRegistrationProvider).draft.key, key);
    await controller.submit();
    await tester.pump();
    expect(container.read(schoolRegistrationProvider).receipt?.id, 12);
    expect(
      tester
          .widget<Text>(find.text('စာရင်းသွင်းမှု အောင်မြင်ပါသည်။'))
          .textAlign,
      TextAlign.center,
    );
    expect(repository.calls, 2);
  });

  testWidgets(
    'class and review cards work on a narrow screen with large text',
    (tester) async {
      tester.view.physicalSize = const Size(320, 700);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final container = ProviderContainer();
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: const TextScaler.linear(1.8)),
              child: child!,
            ),
            home: const SchoolRegistrationPage(),
          ),
        ),
      );
      container.read(schoolRegistrationProvider.notifier).goTo(2);
      await tester.pumpAndSettle();
      expect(find.byType(ClassRecordCard), findsWidgets);
      final maleCount = find.descendant(
        of: find.byKey(const ValueKey('maleStudentCount')),
        matching: find.byType(EditableText),
      );
      await tester.ensureVisible(maleCount);
      await tester.enterText(maleCount, '1');
      await tester.pumpAndSettle();
      await tester.tap(find.text('ရှေ့သို့'));
      await tester.pumpAndSettle();
      final femaleCount = find.descendant(
        of: find.byKey(const ValueKey('femaleStudentCount')),
        matching: find.byType(EditableText),
      );
      expect(
        tester.widget<EditableText>(femaleCount).focusNode.hasFocus,
        isTrue,
      );

      await tester.drag(find.byType(ListView), const Offset(0, -600));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      container.read(schoolRegistrationProvider.notifier).goTo(3);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('ပြင်ဆင်ရန်').hitTestable().first);
      await tester.pumpAndSettle();
      expect(container.read(schoolRegistrationProvider).step, 0);
    },
  );

  testWidgets('discard confirmation returns to the previous route', (
    tester,
  ) async {
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const Scaffold(body: Text('More')),
        ),
        GoRoute(
          path: '/registration',
          builder: (context, state) => const SchoolRegistrationPage(),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(child: MaterialApp.router(routerConfig: router)),
    );
    router.push('/registration');
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text('Log out'), findsNothing);
    await tester.tap(find.text(TranslationRuntime.messages.discardAndLeave));
    await tester.pumpAndSettle();
    expect(find.text('More'), findsOneWidget);
  });
}
