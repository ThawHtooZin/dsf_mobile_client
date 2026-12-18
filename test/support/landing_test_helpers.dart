import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> enterHomeFromLanding(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey('landing-continue')));
  await tester.pumpAndSettle();
}
