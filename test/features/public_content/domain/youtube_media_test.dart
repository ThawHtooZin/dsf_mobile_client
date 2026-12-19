import 'package:dhamma_school_foundation/features/public_content/domain/media/youtube_media.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('YouTubeMedia', () {
    test('accepts watch, shortened, and embed URLs', () {
      expect(
        YouTubeMedia.videoIdFrom('https://www.youtube.com/watch?v=abcd1234'),
        'abcd1234',
      );
      expect(YouTubeMedia.videoIdFrom('https://youtu.be/abcd1234'), 'abcd1234');
      expect(
        YouTubeMedia.videoIdFrom('https://www.youtube.com/embed/abcd1234'),
        'abcd1234',
      );
    });

    test('rejects unsupported hosts and malformed values', () {
      expect(YouTubeMedia.videoIdFrom('https://evil.example/video'), isNull);
      expect(YouTubeMedia.videoIdFrom('javascript:alert(1)'), isNull);
      expect(YouTubeMedia.videoIdFrom(''), isNull);
    });

    test('creates a safe normalized embed URL', () {
      expect(
        YouTubeMedia.embedUrl('https://youtu.be/abcd1234'),
        'https://www.youtube.com/embed/abcd1234',
      );
    });
  });
}
