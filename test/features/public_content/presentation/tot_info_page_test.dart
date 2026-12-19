import 'package:dhamma_school_foundation/features/public_content/presentation/pages/tot_info_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/responsive_test_helpers.dart';

void main() {
  testWidgets('ToT page links both training collections', (tester) async {
    addTearDown(() => resetResponsiveTestViewport(tester));
    setResponsiveTestViewport(tester, const Size(320, 720));

    await tester.pumpWidget(const MaterialApp(home: TotInfoPage()));
    await tester.pump();

    expect(find.text('ToT'), findsOneWidget);
    expect(find.text('Student Teaching Videos'), findsOneWidget);
    expect(find.text('Teacher Training Videos'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
