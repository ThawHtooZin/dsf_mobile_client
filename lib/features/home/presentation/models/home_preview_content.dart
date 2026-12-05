import 'package:flutter/foundation.dart';

enum HomePreviewSection { news, activities, shop }

extension HomePreviewSectionLabel on HomePreviewSection {
  String get label => switch (this) {
    HomePreviewSection.news => 'သတင်းများ',
    HomePreviewSection.activities => 'ဆရာဖြစ်သင်တန်း',
    HomePreviewSection.shop => 'ဈေးဝယ်ရန်',
  };
}

@immutable
class HomePreviewContent {
  const HomePreviewContent({required this.items, required this.shortcuts});

  static const emptyMessage = 'အကြောင်းအရာ မရှိသေးပါ';

  static const preview = HomePreviewContent(
    shortcuts: [
      HomeShortcut(id: 'shop', label: 'ဈေးဝယ်ရန်'),
      HomeShortcut(id: 'tot', label: 'သင်တန်း'),
      HomeShortcut(id: 'media', label: 'မီဒီယာ'),
      HomeShortcut(id: 'guidebook', label: 'လမ်းညွှန်'),
    ],
    items: [
      HomePreviewItem(
        id: 'news-1',
        section: HomePreviewSection.news,
        title: 'DSF 14th Anniversary in News - Part 1',
        summary: 'DSF 14th Anniversary in News - Part 1',
        imageAsset: 'assets/images/news_1.jpg',
        order: 0,
      ),
      HomePreviewItem(
        id: 'news-2',
        section: HomePreviewSection.news,
        title: 'DSF 14th Anniversary in News - Part 1',
        summary: 'DSF 14th Anniversary in News - Part 1',
        imageAsset: 'assets/images/news_2.jpg',
        order: 1,
      ),
      HomePreviewItem(
        id: 'lesson-g1',
        section: HomePreviewSection.activities,
        title: 'G1 - ဗုဒ္ဓဘာသာ သင်ခန်းစာ',
        summary: 'G1',
        imageAsset: 'assets/images/activity_1.jpg',
        order: 0,
      ),
      HomePreviewItem(
        id: 'lesson-g2',
        section: HomePreviewSection.activities,
        title: 'G2 - ဗုဒ္ဓဘာသာ သင်ခန်းစာ',
        summary: 'G2',
        imageAsset: 'assets/images/activity_2.jpg',
        order: 1,
      ),
      HomePreviewItem(
        id: 'shop-book-1',
        section: HomePreviewSection.shop,
        title: 'စီမံခန့်ခွဲမှု လမ်းညွှန်စာအုပ်',
        imageAsset: 'assets/images/shop_1.jpg',
        priceLabel: '၂,၂၀၀ ကျပ်',
        order: 0,
      ),
      HomePreviewItem(
        id: 'shop-book-2',
        section: HomePreviewSection.shop,
        title: 'ဆရာဖြစ်သင်တန်း လမ်းညွှန်စာအုပ်',
        imageAsset: 'assets/images/shop_2.jpg',
        priceLabel: '၃,၀၀၀ ကျပ်',
        order: 1,
      ),
    ],
  );

  final List<HomePreviewItem> items;
  final List<HomeShortcut> shortcuts;

  List<HomePreviewItem> itemsFor(HomePreviewSection section) {
    return items.where((item) => item.section == section).toList();
  }
}

@immutable
class HomePreviewItem {
  const HomePreviewItem({
    required this.id,
    required this.section,
    required this.title,
    required this.order,
    this.summary,
    this.imageAsset,
    this.priceLabel,
  });

  final String id;
  final HomePreviewSection section;
  final String title;
  final String? summary;
  final String? imageAsset;
  final String? priceLabel;
  final int order;
}

@immutable
class HomeShortcut {
  const HomeShortcut({required this.id, required this.label});

  final String id;
  final String label;
}
