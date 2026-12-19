import 'dart:async';

import 'package:carousel_slider/carousel_slider.dart';
import 'package:dhamma_school_foundation/core/localization/translations.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/dsf_theme.dart';
import '../../../../shared/widgets/dsf_asset_image.dart';

class HomeHeroBanner extends StatefulWidget {
  const HomeHeroBanner({super.key});

  static const images = [
    'assets/images/home_hero_1.jpeg',
    'assets/images/home_hero_2.jpeg',
    'assets/images/home_hero_3.jpeg',
    'assets/images/home_hero_4.jpeg',
    'assets/images/home_hero.jpeg',
  ];

  @override
  State<HomeHeroBanner> createState() => _HomeHeroBannerState();
}

class _HomeHeroBannerState extends State<HomeHeroBanner> {
  final _controller = CarouselSliderController();
  final _page = ValueNotifier<int>(0);
  late final AppLifecycleListener _lifecycle;
  bool _tickerEnabled = true;
  bool _reduceMotion = false;
  bool _resumed = true;

  // Keep the slider mounted while the indicators update.
  late final Widget _carousel = CarouselSlider.builder(
    carouselController: _controller,
    itemCount: HomeHeroBanner.images.length,
    options: CarouselOptions(
      aspectRatio: 2.1,
      viewportFraction: 1,
      enableInfiniteScroll: true,
      autoPlay: true,
      autoPlayInterval: const Duration(seconds: 6),
      autoPlayAnimationDuration: const Duration(milliseconds: 400),
      autoPlayCurve: Curves.easeInOut,
      onPageChanged: (index, _) => _page.value = index,
    ),
    itemBuilder: (context, index, _) {
      watchLocale(context);
      return DsfAssetImage(
        assetName: HomeHeroBanner.images[index],
        width: double.infinity,
        height: double.infinity,
        semanticLabel: tr('DSF Home hero image'),
      );
    },
  );

  @override
  void initState() {
    super.initState();
    final state = WidgetsBinding.instance.lifecycleState;
    _resumed = state == null || state == AppLifecycleState.resumed;
    _lifecycle = AppLifecycleListener(
      onStateChange: (state) {
        _resumed = state == AppLifecycleState.resumed;
        _syncPlayback();
      },
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _tickerEnabled = TickerMode.of(context);
    _reduceMotion =
        MediaQuery.disableAnimationsOf(context) ||
        MediaQuery.accessibleNavigationOf(context);
    _syncPlayback();
  }

  void _syncPlayback() {
    if (!_controller.ready) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _syncPlayback();
      });
      return;
    }
    if (_tickerEnabled && _resumed && !_reduceMotion) {
      _controller.startAutoPlay();
    } else {
      _controller.stopAutoPlay();
    }
  }

  void _goToPage(int index) {
    if (!_controller.ready || index == _page.value) return;
    if (_reduceMotion) {
      _controller.jumpToPage(index);
    } else {
      unawaited(
        _controller.animateToPage(
          index,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        ),
      );
    }
  }

  void _afterTouch(PointerEvent _) {
    // The package resumes autoplay after a touch. Restore the current policy
    // after its gesture handlers finish.
    scheduleMicrotask(() {
      if (mounted) _syncPlayback();
    });
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _page.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(DsfRadii.group),
      child: AspectRatio(
        aspectRatio: 2.1,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Listener(
              onPointerUp: _afterTouch,
              onPointerCancel: _afterTouch,
              child: _carousel,
            ),
            Positioned(
              bottom: DsfSpacing.xs,
              left: 0,
              right: 0,
              child: Center(
                child: ValueListenableBuilder<int>(
                  valueListenable: _page,
                  builder: (context, page, _) => Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (
                        var index = 0;
                        index < HomeHeroBanner.images.length;
                        index++
                      )
                        Semantics(
                          button: true,
                          selected: index == page,
                          label:
                              '${index + 1} / ${HomeHeroBanner.images.length}',
                          onTap: () => _goToPage(index),
                          child: ExcludeSemantics(
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () => _goToPage(index),
                              child: SizedBox(
                                width: 18,
                                height: 24,
                                child: Center(
                                  child: AnimatedContainer(
                                    duration: _reduceMotion
                                        ? Duration.zero
                                        : const Duration(milliseconds: 200),
                                    width: index == page ? 10 : 4,
                                    height: 4,
                                    decoration: BoxDecoration(
                                      color: index == page
                                          ? Colors.white
                                          : Colors.white70,
                                      borderRadius: BorderRadius.circular(4),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withValues(
                                            alpha: 0.55,
                                          ),
                                          blurRadius: 3,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
