import 'package:carousel_slider/carousel_slider.dart';
import 'package:dhamma_school_foundation/features/home/presentation/widgets/home_hero_banner.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget buildBanner({bool reduceMotion = false, bool active = true}) {
    return MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: reduceMotion),
        child: Scaffold(
          body: TickerMode(enabled: active, child: const HomeHeroBanner()),
        ),
      ),
    );
  }

  testWidgets('swipes and selects slides with the indicators', (tester) async {
    await tester.pumpWidget(buildBanner(reduceMotion: true));
    expect(find.byType(CarouselSlider), findsOneWidget);
    final pages = tester.widget<PageView>(find.byType(PageView)).controller!;
    final firstPage = pages.page!;
    expect(HomeHeroBanner.images, hasLength(5));

    await tester.drag(find.byType(PageView), const Offset(-600, 0));
    await tester.pumpAndSettle();
    expect(pages.page, firstPage + 1);
    await tester.pump(const Duration(seconds: 12));
    expect(pages.page, firstPage + 1);

    await tester.tap(find.bySemanticsLabel('5 / 5'));
    await tester.pumpAndSettle();
    expect((pages.page! - firstPage).round() % HomeHeroBanner.images.length, 4);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('advances automatically only while active', (tester) async {
    await tester.pumpWidget(buildBanner());
    final pages = tester.widget<PageView>(find.byType(PageView)).controller!;
    final firstPage = pages.page!;
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
    expect(pages.page, firstPage + 1);

    await tester.pumpWidget(buildBanner(active: false));
    await tester.pump(const Duration(seconds: 12));
    expect(pages.page, firstPage + 1);

    await tester.pumpWidget(buildBanner(reduceMotion: true));
    await tester.pump(const Duration(seconds: 12));
    expect(pages.page, firstPage + 1);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
