import 'package:dhamma_school_foundation/core/localization/language_selector.dart';
import 'package:dhamma_school_foundation/core/localization/locale_provider.dart';
import 'package:dhamma_school_foundation/core/localization/translations.dart';
import 'package:dhamma_school_foundation/core/navigation/main_tab_shell.dart';
import 'package:dhamma_school_foundation/core/navigation/page_links.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/dsf_theme.dart';
import '../../../../shared/widgets/dsf_asset_image.dart';

class LandingPage extends ConsumerStatefulWidget {
  const LandingPage({super.key});

  @override
  ConsumerState<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends ConsumerState<LandingPage>
    with SingleTickerProviderStateMixin {
  static const _entranceSteps = 4;
  static const _entranceDuration = Duration(seconds: 3);
  static const _welcomeMessage = 'ပညာပြည့်ဝ နှလုံးလှဖို့ ဓမ္မအမွေ ဖြန့်ဝေစို့';

  late final AnimationController _entranceController;
  late final _LandingEntrance _logoEntrance;
  late final _LandingEntrance _organizationEntrance;
  late final _LandingEntrance _welcomeEntrance;
  late final _LandingEntrance _buttonEntrance;

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      duration: _entranceDuration,
      vsync: this,
    )..forward();
    _logoEntrance = _createEntrance(0);
    _organizationEntrance = _createEntrance(1);
    _welcomeEntrance = _createEntrance(2);
    _buttonEntrance = _createEntrance(3);
  }

  _LandingEntrance _createEntrance(int step) {
    final entrance = CurvedAnimation(
      parent: _entranceController,
      curve: Interval(
        step / _entranceSteps,
        (step + 1) / _entranceSteps,
        curve: Curves.easeOutCubic,
      ),
    );

    return _LandingEntrance(
      opacity: Tween<double>(begin: 0, end: 1).animate(entrance),
      position: Tween<Offset>(
        begin: const Offset(0, -0.08),
        end: Offset.zero,
      ).animate(entrance),
    );
  }

  Widget _animateEntrance({
    required String element,
    required _LandingEntrance entrance,
    required Widget child,
  }) {
    return FadeTransition(
      key: ValueKey('landing-$element-fade'),
      opacity: entrance.opacity,
      child: SlideTransition(
        key: ValueKey('landing-$element-slide'),
        position: entrance.position,
        child: child,
      ),
    );
  }

  @override
  void dispose() {
    _entranceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider);
    final organizationName = tr('Dhamma School Foundation (Baho)');
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [DsfColors.landingStart, DsfColors.landingEnd],
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final logoSize = ((constraints.maxWidth - DsfSpacing.xl * 2) / 2)
                  .clamp(156.0, 192.0)
                  .toDouble();

              return Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    top: constraints.maxHeight * 0.25,
                    bottom: constraints.maxHeight * 0.18,
                    left: -DsfSpacing.md,
                    right: -DsfSpacing.md,
                    child: IgnorePointer(
                      child: Transform.scale(
                        scale: 1.08,
                        child: Opacity(
                          opacity: 0.14,
                          child: Image.asset(
                            'assets/images/landing_crest_watermark.png',
                            key: const ValueKey('landing-watermark'),
                            fit: BoxFit.contain,
                            excludeFromSemantics: true,
                          ),
                        ),
                      ),
                    ),
                  ),
                  SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: DsfSpacing.xl,
                          vertical: DsfSpacing.lg,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              children: [
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: Tooltip(
                                    message: tr('Choose language'),
                                    child: TextButton.icon(
                                      key: const ValueKey('landing-language'),
                                      onPressed: () =>
                                          showLanguagePicker(context, ref),
                                      style: TextButton.styleFrom(
                                        foregroundColor: Colors.white,
                                        backgroundColor: Colors.white
                                            .withValues(alpha: 0.16),
                                        side: BorderSide(
                                          color: Colors.white.withValues(
                                            alpha: 0.25,
                                          ),
                                        ),
                                        shape: const StadiumBorder(),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: DsfSpacing.md,
                                          vertical: DsfSpacing.xs,
                                        ),
                                      ),
                                      icon: const Icon(
                                        Icons.translate,
                                        size: 16,
                                      ),
                                      label: Text(
                                        locale.languageCode == 'my'
                                            ? 'မြန်မာ'
                                            : 'English',
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: DsfSpacing.md),
                                _animateEntrance(
                                  element: 'logo',
                                  entrance: _logoEntrance,
                                  child: DsfAssetImage(
                                    key: const ValueKey('landing-logo'),
                                    assetName:
                                        'assets/images/dhammaschoollogo.png',
                                    width: logoSize,
                                    height: logoSize,
                                    fit: BoxFit.contain,
                                    semanticLabel: organizationName,
                                  ),
                                ),
                                const SizedBox(height: DsfSpacing.xl),
                                _animateEntrance(
                                  element: 'organization',
                                  entrance: _organizationEntrance,
                                  child: Column(
                                    children: [
                                      Text(
                                        organizationName,
                                        key: const ValueKey(
                                          'landing-organization',
                                        ),
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: DsfTypography.title,
                                          fontWeight: FontWeight.w600,
                                          height: 1.55,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: DsfSpacing.lg),
                                _animateEntrance(
                                  element: 'welcome',
                                  entrance: _welcomeEntrance,
                                  child: _LandingHeadline(
                                    message: _welcomeMessage,
                                    heightLimit: constraints.maxHeight * 0.25,
                                  ),
                                ),
                              ],
                            ),
                            _animateEntrance(
                              element: 'button',
                              entrance: _buttonEntrance,
                              child: Column(
                                children: [
                                  SizedBox(
                                    width: double.infinity,
                                    child: ElevatedButton(
                                      key: const ValueKey('landing-continue'),
                                      onPressed: () => MainTabs.home(context),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor:
                                            DsfColors.landingAction,
                                        foregroundColor: DsfColors.primary,
                                        elevation: 0,
                                        minimumSize: const Size.fromHeight(40),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: DsfSpacing.md,
                                          vertical: DsfSpacing.xs,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            DsfRadii.group,
                                          ),
                                        ),
                                      ),
                                      child: Row(
                                        children: [
                                          const SizedBox(width: 20),
                                          Expanded(
                                            child: Text(
                                              tr('Get started'),
                                              textAlign: TextAlign.center,
                                              style: const TextStyle(
                                                fontSize: DsfTypography.body,
                                                fontWeight: FontWeight.w600,
                                                height: 1.3,
                                              ),
                                            ),
                                          ),
                                          const Icon(
                                            Icons.chevron_right,
                                            size: 20,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: DsfSpacing.sm),
                                  Wrap(
                                    alignment: WrapAlignment.center,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    spacing: DsfSpacing.sm,
                                    children: [
                                      Text(
                                        tr('Already a member?'),
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: DsfTypography.label,
                                        ),
                                      ),
                                      OutlinedButton(
                                        key: const ValueKey('landing-sign-in'),
                                        onPressed: () => PageLinks.open(
                                          context,
                                          Uri(
                                            path: '/sign-in',
                                            queryParameters: {
                                              'next': MainTabs.homePath,
                                            },
                                          ).toString(),
                                        ),
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: Colors.white,
                                          side: const BorderSide(
                                            color: Colors.white,
                                          ),
                                          shape: const StadiumBorder(),
                                          minimumSize: const Size(0, 40),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: DsfSpacing.lg,
                                            vertical: DsfSpacing.xs,
                                          ),
                                        ),
                                        child: Text(
                                          tr('Sign In'),
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Fits the headline to two lines and keeps them balanced on wide screens.
class _LandingHeadline extends StatelessWidget {
  const _LandingHeadline({
    required this.message,
    required this.heightLimit,
  });

  final String message;
  final double heightLimit;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        if (width <= 0 || !width.isFinite || heightLimit <= 0) {
          return const SizedBox.shrink();
        }

        final baseStyle = DefaultTextStyle.of(context).style.merge(
          const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            height: 1.45,
          ),
        );
        final painter = TextPainter(
          textDirection: Directionality.of(context),
          textAlign: TextAlign.center,
          textScaler: MediaQuery.textScalerOf(context),
          locale: Localizations.maybeLocaleOf(context),
          textHeightBehavior: DefaultTextStyle.of(context).textHeightBehavior,
        );

        void measure(double fontSize, double maxWidth) {
          painter.text = TextSpan(
            text: message,
            style: baseStyle.copyWith(fontSize: fontSize),
          );
          painter.layout(maxWidth: maxWidth);
        }

        // Find the largest size that leaves room for two lines.
        var low = 1.0;
        var high = width > heightLimit ? width : heightLimit;
        for (var i = 0; i < 20; i++) {
          final size = (low + high) / 2;
          measure(size, width);
          final lines = painter.computeLineMetrics().length;
          final height = lines == 1 ? painter.height * 2 : painter.height;
          if (lines <= 2 && height <= heightLimit) {
            low = size;
          } else {
            high = size;
          }
        }

        // Limit the text width so a wide display still shows two lines.
        var narrow = 0.0;
        var wide = width;
        for (var i = 0; i < 20; i++) {
          final candidate = (narrow + wide) / 2;
          measure(low, candidate);
          if (painter.computeLineMetrics().length <= 2) {
            wide = candidate;
          } else {
            narrow = candidate;
          }
        }
        final textWidth = (wide + 1).clamp(0.0, width).toDouble();
        painter.dispose();

        return SizedBox(
          width: textWidth,
          child: Text(
            message,
            textAlign: TextAlign.center,
            maxLines: 2,
            style: baseStyle.copyWith(fontSize: low),
          ),
        );
      },
    );
  }
}

class _LandingEntrance {
  const _LandingEntrance({required this.opacity, required this.position});

  final Animation<double> opacity;
  final Animation<Offset> position;
}
