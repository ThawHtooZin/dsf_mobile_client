import 'package:dsf_mobile_client/core/navigation/main_tab_shell.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/dsf_theme.dart';
import '../../../../shared/widgets/dsf_asset_image.dart';

class LandingPage extends StatefulWidget {
  const LandingPage({super.key});

  @override
  State<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingPage>
    with SingleTickerProviderStateMixin {
  static const _entranceSteps = 4;
  static const _entranceDuration = Duration(seconds: 3);
  static const _organizationName = 'ဓမ္မစကူးလ် ဖောင်ဒေးရှင်း(ဗဟိုရုံး)';
  static const _welcomeMessage = 'ပညာပြည့်ဝ နှလုံးလှဖို့ ဓမ္မအမွေ ဖြန့်ဝေစို့';
  static const _continueLabel = 'စတင်အသုံးပြုရန်';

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
                                    semanticLabel: _organizationName,
                                  ),
                                ),
                                const SizedBox(height: DsfSpacing.xl),
                                _animateEntrance(
                                  element: 'organization',
                                  entrance: _organizationEntrance,
                                  child: Column(
                                    children: [
                                      Text(
                                        _organizationName,
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 19,
                                          fontWeight: FontWeight.w500,
                                          height: 1.55,
                                        ),
                                      ),
                                      SizedBox(height: DsfSpacing.sm),
                                      Text(
                                        'ဓမ္မစကူးလ်',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: DsfTypography.hero,
                                          fontWeight: FontWeight.w700,
                                          height: 1.4,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: DsfSpacing.lg),
                                _animateEntrance(
                                  element: 'welcome',
                                  entrance: _welcomeEntrance,
                                  child: Text(
                                    _welcomeMessage,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: DsfTypography.hero,
                                      fontWeight: FontWeight.w600,
                                      height: 1.55,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            _animateEntrance(
                              element: 'button',
                              entrance: _buttonEntrance,
                              child: SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  key: const ValueKey('landing-continue'),
                                  onPressed: () => MainTabs.home(context),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: DsfColors.landingAction,
                                    foregroundColor: DsfColors.primary,
                                    minimumSize: const Size.fromHeight(48),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: DsfSpacing.md,
                                      vertical: DsfSpacing.sm,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(
                                        DsfRadii.group,
                                      ),
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          _continueLabel,
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(
                                            fontSize: DsfTypography.section,
                                            fontWeight: FontWeight.w600,
                                            height: 1.5,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: DsfSpacing.sm),
                                      const Icon(Icons.chevron_right),
                                    ],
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
              );
            },
          ),
        ),
      ),
    );
  }
}

class _LandingEntrance {
  const _LandingEntrance({required this.opacity, required this.position});

  final Animation<double> opacity;
  final Animation<Offset> position;
}
