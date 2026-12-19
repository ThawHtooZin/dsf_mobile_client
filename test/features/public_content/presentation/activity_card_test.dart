import 'package:dhamma_school_foundation/features/public_content/domain/entities/public_content_models.dart';
import 'package:dhamma_school_foundation/features/public_content/presentation/widgets/activity_card.dart';
import 'package:dhamma_school_foundation/features/public_content/presentation/widgets/activity_thumbnail.dart';
import 'package:dhamma_school_foundation/features/public_content/presentation/widgets/activity_youtube_media.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  testWidgets('video cards show a still thumbnail and open the activity', (
    tester,
  ) async {
    const activity = Activity(
      id: 42,
      title: 'School event',
      description: '',
      mediaType: 'video',
      media: [
        ContentMediaItem(kind: 'video', url: 'https://youtu.be/abcd1234'),
      ],
    );
    final router = GoRouter(
      initialLocation: '/activities',
      routes: [
        GoRoute(
          path: '/activities',
          builder: (_, _) => const Scaffold(body: ActivityCard(item: activity)),
        ),
        GoRoute(
          path: '/activities/:id',
          builder: (_, state) =>
              Scaffold(body: Text(state.pathParameters['id']!)),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(child: MaterialApp.router(routerConfig: router)),
    );

    expect(find.byType(ActivityYouTubeMedia), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    final image = tester.widget<Image>(find.byType(Image));
    expect(
      (image.image as NetworkImage).url,
      'https://img.youtube.com/vi/abcd1234/hqdefault.jpg',
    );

    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.videocam_outlined), findsOneWidget);
    await tester.tap(find.text('School event'));
    await tester.pumpAndSettle();
    expect(find.text('42'), findsOneWidget);
  });

  testWidgets('activities without thumbnails use a static placeholder', (
    tester,
  ) async {
    const activity = Activity(
      id: 1,
      title: 'Event',
      description: '',
      mediaType: 'image',
    );
    await tester.pumpWidget(
      const MaterialApp(
        home: SizedBox(
          width: 96,
          height: 54,
          child: ActivityThumbnail(item: activity),
        ),
      ),
    );
    expect(find.byIcon(Icons.image_outlined), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });
}
