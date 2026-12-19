import 'package:dhamma_school_foundation/features/public_content/domain/entities/public_content_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Announcement parsing', () {
    test('maps public fields and missing optional media', () {
      final item = Announcement.fromJson({
        'id': 7,
        'title': 'School Notice',
        'content': 'Full public content.',
        'status': true,
        'image_url': null,
        'publish_at': null,
        'created_at': '2026-12-05T10:00:00Z',
      });

      expect(item.id, 7);
      expect(item.title, 'School Notice');
      expect(item.content, 'Full public content.');
      expect(item.imageUrl, isNull);
      expect(item.publishAt, isNull);
    });
  });

  group('Activity parsing', () {
    test('maps image media', () {
      final item = Activity.fromJson({
        'id': 8,
        'title': 'Community Day',
        'description': 'Activity description',
        'media_type': 'image',
        'image_url': 'https://example.test/activity.jpg',
        'video_url': null,
        'youtube_embed_url': null,
      });

      expect(item.mediaType, 'image');
      expect(item.imageUrl, isNotNull);
      expect(item.videoUrl, isNull);
    });

    test('maps video media and invalid media fallback', () {
      final valid = Activity.fromJson({
        'id': 9,
        'title': 'Video',
        'description': '',
        'media_type': 'video',
        'video_url': 'https://youtu.be/abcd1234',
        'youtube_embed_url': 'https://www.youtube.com/embed/abcd1234',
      });
      final invalid = Activity.fromJson({
        'id': 10,
        'title': 'Invalid',
        'description': '',
        'media_type': 'video',
        'video_url': 'https://evil.example/video',
        'youtube_embed_url': null,
      });

      expect(valid.youtubeEmbedUrl, contains('youtube.com/embed'));
      expect(invalid.youtubeEmbedUrl, isNull);
    });
  });
}
