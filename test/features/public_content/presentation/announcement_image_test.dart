import 'package:dhamma_school_foundation/core/network/api_client.dart';
import 'package:dhamma_school_foundation/core/network/api_config.dart';
import 'package:dhamma_school_foundation/features/public_content/domain/media/public_image_url.dart';
import 'package:dhamma_school_foundation/features/public_content/presentation/widgets/public_content_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PublicImageUrl', () {
    test('resolves loopback image hosts against the configured API origin', () {
      expect(
        PublicImageUrl.resolve(
          'http://127.0.0.1:8000/storage/notice.jpg?size=large',
          apiBaseUrl: 'https://api.example.test:8443',
        ),
        'https://api.example.test:8443/storage/notice.jpg?size=large',
      );
    });

    test('preserves public hosts and loopback API origins', () {
      expect(
        PublicImageUrl.resolve(
          'https://cdn.example.test/notice.jpg',
          apiBaseUrl: 'https://api.example.test',
        ),
        'https://cdn.example.test/notice.jpg',
      );
      expect(
        PublicImageUrl.resolve(
          'http://localhost/storage/notice.jpg',
          apiBaseUrl: 'http://127.0.0.1:8000',
        ),
        'http://localhost/storage/notice.jpg',
      );
    });
  });

  testWidgets('uses the resolved URL and shows a fallback on load failure', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          apiConfigProvider.overrideWithValue(
            ApiConfig.fromValues(
              apiBaseUrl: 'https://api.example.test',
              authOrigin: 'https://api.example.test',
            ),
          ),
        ],
        child: const MaterialApp(
          home: SizedBox(
            width: 120,
            height: 90,
            child: PublicContentImage(
              url: 'http://localhost:8000/storage/missing.jpg',
            ),
          ),
        ),
      ),
    );

    final image = tester.widget<Image>(find.byType(Image));
    expect(
      (image.image as NetworkImage).url,
      'https://api.example.test/storage/missing.jpg',
    );

    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.image_not_supported_outlined), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
