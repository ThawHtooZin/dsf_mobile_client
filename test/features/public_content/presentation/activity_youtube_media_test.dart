import 'package:dhamma_school_foundation/features/public_content/presentation/widgets/activity_youtube_media.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders a recoverable fallback for an invalid URL', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: ActivityYouTubeMedia(source: 'https://video.example.invalid/x'),
      ),
    );

    expect(find.text('This video is unavailable.'), findsOneWidget);
  });

  testWidgets('marks an uninitialized player as failed after the timeout', (
    tester,
  ) async {
    final startup = YouTubePlayerStartupGuard(onChanged: () {});
    addTearDown(startup.dispose);

    expect(startup.status, YouTubePlayerStartupStatus.loading);
    await tester.pump(const Duration(seconds: 9));
    expect(startup.status, YouTubePlayerStartupStatus.loading);
    await tester.pump(const Duration(seconds: 1));
    expect(startup.status, YouTubePlayerStartupStatus.failed);
  });

  testWidgets('keeps a ready player out of the failure state', (tester) async {
    final startup = YouTubePlayerStartupGuard(onChanged: () {});
    addTearDown(startup.dispose);
    startup.markReady();

    await tester.pump(const Duration(seconds: 21));

    expect(startup.status, YouTubePlayerStartupStatus.ready);
  });

  testWidgets('marks a controller error as a recoverable failure', (
    tester,
  ) async {
    final startup = YouTubePlayerStartupGuard(onChanged: () {});
    addTearDown(startup.dispose);
    startup.markFailed();

    expect(startup.status, YouTubePlayerStartupStatus.failed);
  });
}
