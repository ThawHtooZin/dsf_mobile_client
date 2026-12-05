import 'package:dsf_mobile_client/features/home/presentation/models/home_preview_content.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('HomePreviewContent', () {
    const content = HomePreviewContent.preview;

    test('keeps two ordered cards in each approved section', () {
      for (final section in HomePreviewSection.values) {
        final items = content.itemsFor(section);

        expect(items, hasLength(2));
        expect(items.map((item) => item.order), orderedEquals([0, 1]));
      }

      expect(content.items.map((item) => item.id).toSet(), hasLength(6));
    });

    test('uses the approved section labels', () {
      expect(HomePreviewSection.news.label, 'သတင်းများ');
      expect(HomePreviewSection.activities.label, 'ဆရာဖြစ်သင်တန်း');
      expect(HomePreviewSection.shop.label, 'ဈေးဝယ်ရန်');
    });

    test('contains four shortcuts and the approved shop prices', () {
      expect(content.shortcuts, hasLength(4));
      expect(
        content
            .itemsFor(HomePreviewSection.shop)
            .map((item) => item.priceLabel),
        orderedEquals(['၂,၂၀၀ ကျပ်', '၃,၀၀၀ ကျပ်']),
      );
      expect(
        content
            .itemsFor(HomePreviewSection.shop)
            .map((item) => item.imageAsset),
        orderedEquals(['assets/images/shop_1.jpg', 'assets/images/shop_2.jpg']),
      );
    });

    test('assigns supplied images to news and training cards', () {
      expect(
        content
            .itemsFor(HomePreviewSection.news)
            .map((item) => item.imageAsset),
        orderedEquals(['assets/images/news_1.jpg', 'assets/images/news_2.jpg']),
      );
      expect(
        content
            .itemsFor(HomePreviewSection.activities)
            .map((item) => item.imageAsset),
        orderedEquals([
          'assets/images/activity_1.jpg',
          'assets/images/activity_2.jpg',
        ]),
      );
    });

    test('returns an empty list for sections without preview content', () {
      const emptyContent = HomePreviewContent(items: [], shortcuts: []);

      for (final section in HomePreviewSection.values) {
        expect(emptyContent.itemsFor(section), isEmpty);
      }
    });
  });
}
