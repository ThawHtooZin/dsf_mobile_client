import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  testWidgets('public content routes stay within the existing router', (
    tester,
  ) async {
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => Builder(
            builder: (context) => Scaffold(
              body: Column(
                children: [
                  ElevatedButton(
                    key: const ValueKey('open-announcements'),
                    onPressed: () => context.push('/announcements'),
                    child: const Text('Announcements'),
                  ),
                  ElevatedButton(
                    key: const ValueKey('open-activities'),
                    onPressed: () => context.push('/activities'),
                    child: const Text('Activities'),
                  ),
                ],
              ),
            ),
          ),
        ),
        GoRoute(
          path: '/announcements',
          builder: (_, _) =>
              const Scaffold(body: Center(child: Text('Announcements'))),
        ),
        GoRoute(
          path: '/announcements/:announcementId',
          builder: (_, state) => Scaffold(
            body: Text(
              'Announcement ${state.pathParameters['announcementId']}',
            ),
          ),
        ),
        GoRoute(
          path: '/activities',
          builder: (_, _) =>
              const Scaffold(body: Center(child: Text('Activities'))),
        ),
        GoRoute(
          path: '/activities/:activityId',
          builder: (_, state) => Scaffold(
            body: Text('Activity ${state.pathParameters['activityId']}'),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(child: MaterialApp.router(routerConfig: router)),
    );
    await tester.pump();

    await tester.tap(find.byKey(const ValueKey('open-announcements')));
    await tester.pump();
    expect(find.byKey(const ValueKey('announcement-list')), findsNothing);

    router.go('/');
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('open-activities')));
    await tester.pump();
    expect(find.byKey(const ValueKey('activity-list')), findsNothing);

    expect(tester.takeException(), isNull);
  });
}
