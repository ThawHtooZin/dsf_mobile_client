import 'package:dhamma_school_foundation/core/navigation/page_links.dart';
import 'package:dhamma_school_foundation/core/localization/translations.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/dsf_theme.dart';

class HomeBottomNavigation extends StatelessWidget {
  const HomeBottomNavigation({super.key, this.currentIndex = 0, this.onTap});

  final int currentIndex;
  final ValueChanged<int>? onTap;

  @override
  Widget build(BuildContext context) {
    watchLocale(context);
    return DecoratedBox(
      key: const ValueKey('home-bottom-navigation'),
      decoration: BoxDecoration(
        color: DsfColors.primary,
        border: Border(
          top: BorderSide(color: Colors.white.withValues(alpha: 0.18)),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: DsfSpacing.md,
            vertical: 4,
          ),
          child: Row(
            children: [
              Expanded(
                child: _BottomNavigationItem(
                  key: const ValueKey('home-nav-home'),
                  icon: currentIndex == 0 ? Icons.home : Icons.home_outlined,
                  label: tr("ပင်မ"),
                  selected: currentIndex == 0,
                  onTap: () => onTap?.call(0),
                ),
              ),
              Expanded(
                child: _BottomNavigationItem(
                  key: const ValueKey('home-nav-shop'),
                  icon: currentIndex == 1
                      ? Icons.storefront
                      : Icons.storefront_outlined,
                  label: tr('ဈေးဝယ်'),
                  selected: currentIndex == 1,
                  onTap: () => onTap?.call(1),
                ),
              ),
              Expanded(
                child: Semantics(
                  button: true,
                  label: tr("Open More page"),
                  child: _BottomNavigationItem(
                    key: const ValueKey('home-more-button'),
                    icon: currentIndex == 2
                        ? Icons.grid_view_rounded
                        : Icons.grid_view_outlined,
                    label: tr("ပိုမို"),
                    selected: currentIndex == 2,
                    onTap: () {
                      onTap?.call(2);
                      PageLinks.open(context, '/more');
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BottomNavigationItem extends StatelessWidget {
  const _BottomNavigationItem({
    super.key,
    required this.icon,
    required this.label,
    this.selected = false,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    watchLocale(context);
    final color = selected
        ? Colors.white
        : Colors.white.withValues(alpha: 0.78);

    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(DsfRadii.card),
          splashColor: Colors.white.withValues(alpha: 0.14),
          highlightColor: Colors.white.withValues(alpha: 0.10),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 66),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: DsfSpacing.xs,
                vertical: 2,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedContainer(
                    duration: MediaQuery.disableAnimationsOf(context)
                        ? Duration.zero
                        : const Duration(milliseconds: 180),
                    curve: Curves.easeOut,
                    width: 52,
                    height: 30,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: selected ? Colors.white : Colors.transparent,
                      borderRadius: BorderRadius.circular(DsfRadii.pill),
                    ),
                    child: Icon(
                      icon,
                      color: selected ? DsfColors.primary : color,
                      size: 23,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    tr(label),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: color,
                      fontSize: DsfTypography.caption,
                      height: 1.15,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
