import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/dsf_theme.dart';

class HomeBottomNavigation extends StatelessWidget {
  const HomeBottomNavigation({super.key, this.currentIndex = 0, this.onTap});

  final int currentIndex;
  final ValueChanged<int>? onTap;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      key: const ValueKey('home-bottom-navigation'),
      color: DsfColors.primary,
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
                  icon: currentIndex == 0 ? Icons.home : Icons.home_outlined,
                  label: 'ပင်မ',
                  selected: currentIndex == 0,
                  onTap: () => onTap?.call(0),
                ),
              ),
              Expanded(
                child: _BottomNavigationItem(
                  icon: currentIndex == 1
                      ? Icons.storefront
                      : Icons.storefront_outlined,
                  label: 'ဈေးဝယ်',
                  selected: currentIndex == 1,
                  onTap: () => onTap?.call(1),
                ),
              ),
              Expanded(
                child: Semantics(
                  button: true,
                  label: 'Open More page',
                  child: _BottomNavigationItem(
                    key: const ValueKey('home-more-button'),
                    icon: currentIndex == 2
                        ? Icons.grid_view_rounded
                        : Icons.grid_view_outlined,
                    label: 'ပိုမို',
                    selected: currentIndex == 2,
                    onTap: () {
                      onTap?.call(2);
                      context.push('/more');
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
    final color = selected
        ? Colors.white
        : Colors.white.withValues(alpha: 0.78);

    return Semantics(
      selected: selected,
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
                  Icon(icon, color: color, size: 23),
                  const SizedBox(height: 2),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: color,
                      fontSize: 11,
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
