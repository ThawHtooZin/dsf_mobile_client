import 'package:dhamma_school_foundation/features/public_content/domain/entities/public_content_models.dart';
import 'package:dhamma_school_foundation/features/public_content/presentation/widgets/public_content_preview_cards.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  testWidgets('announcement preview fits a 320px viewport', (tester) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => Scaffold(
            body: AnnouncementPreviewCard(
              item: const Announcement(
                id: 1,
                title: 'A very long announcement title that should wrap safely',
                content:
                    'Long content should remain readable without horizontal overflow.',
                status: true,
              ),
            ),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byKey(const ValueKey('home-announcement-1')), findsOneWidget);
  });
}
