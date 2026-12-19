import 'package:dhamma_school_foundation/features/public_content/presentation/widgets/activity_youtube_media.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('iOS registers the YouTube webview on a cold launch', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: ActivityYouTubeMedia(
              source: 'https://www.youtube.com/watch?v=M7lc1UVf-VE',
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(YoutubePlayer), findsOneWidget);
    expect(find.byType(UiKitView), findsOneWidget);

    await tester.runAsync(
      () => Future<void>.delayed(const Duration(seconds: 2)),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
