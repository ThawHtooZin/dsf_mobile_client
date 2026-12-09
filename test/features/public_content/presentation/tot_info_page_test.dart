import 'package:dsf_mobile_client/features/public_content/presentation/pages/tot_info_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/responsive_test_helpers.dart';

void main() {
  testWidgets('ToT page shows its concise empty profile state', (tester) async {
    addTearDown(() => resetResponsiveTestViewport(tester));
    setResponsiveTestViewport(tester, const Size(320, 720));

    await tester.pumpWidget(const MaterialApp(home: TotInfoPage()));
    await tester.pump();

    expect(find.text('ToT'), findsOneWidget);
    expect(
      find.text('Profile information will be added soon.'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}
