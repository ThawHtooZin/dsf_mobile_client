import 'package:dhamma_school_foundation/app/dsf_app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('app opens on the Landing Page route', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: DsfApp()));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('landing-organization')), findsOneWidget);
  });

  testWidgets('app respects the device text scale', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.8;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(const ProviderScope(child: DsfApp()));
    await tester.pumpAndSettle();

    final textScaler = MediaQuery.textScalerOf(
      tester.element(find.byKey(const ValueKey('landing-organization'))),
    );
    expect(textScaler.scale(16), closeTo(28.8, 0.01));
  });
}
