import 'package:dsf_mobile_client/app/dsf_app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('app opens on the Landing Page route', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: DsfApp()));
    await tester.pumpAndSettle();

    expect(find.text('Dhamma School'), findsOneWidget);
  });

  testWidgets('app scales text 25 percent larger', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: DsfApp()));
    await tester.pumpAndSettle();

    final textScaler = MediaQuery.textScalerOf(
      tester.element(find.text('Dhamma School')),
    );
    expect(textScaler.scale(16), 20);
  });
}
