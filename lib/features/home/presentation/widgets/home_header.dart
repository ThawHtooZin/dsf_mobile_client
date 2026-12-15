import 'package:flutter/material.dart';

import '../../../../core/theme/dsf_theme.dart';
import '../../../../shared/widgets/dsf_asset_image.dart';

class HomeHeader extends StatefulWidget {
  const HomeHeader({
    super.key,
    this.onLanguageTap,
    this.onNotificationsTap,
    this.onProfileTap,
    this.unreadCount,
    this.hasUnread = false,
  });

  final VoidCallback? onLanguageTap;
  final VoidCallback? onNotificationsTap;
  final VoidCallback? onProfileTap;
  final int? unreadCount;
  final bool hasUnread;

  @override
  State<HomeHeader> createState() => _HomeHeaderState();
}

class _HomeHeaderState extends State<HomeHeader> {
  bool _pressedEn = false;
  bool _pressedNotifications = false;
  bool _pressedProfile = false;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: DsfColors.primary,
      child: SafeArea(
        bottom: false,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: DsfSpacing.md,
              vertical: DsfSpacing.sm,
            ),
            child: Row(
              children: [
                const DsfAssetImage(
                  assetName: 'assets/images/dhammaschoollogo.png',
                  width: 56,
                  height: 56,
                  fit: BoxFit.contain,
                  semanticLabel: 'Dhamma School Foundation logo',
                ),
                const SizedBox(width: DsfSpacing.sm),
                const Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: DsfSpacing.md),
                    child: Text(
                      'ဓမ္မစကူးလ်\nဖောင်ဒေးရှင်း(ဗဟိုရုံး)',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        height: 1.25,
                      ),
                    ),
                  ),
                ),
                _CircleFadeButton(
                  pressed: _pressedEn,
                  onPressedChange: (v) => setState(() => _pressedEn = v),
                  onTap: widget.onLanguageTap,
                  child: const _HeaderIndicator(label: 'EN'),
                ),
                const SizedBox(width: 4),
                _CircleFadeButton(
                  pressed: _pressedNotifications,
                  onPressedChange: (v) =>
                      setState(() => _pressedNotifications = v),
                  onTap: widget.onNotificationsTap,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      const _HeaderIcon(
                        icon: Icons.notifications_none_outlined,
                        label: 'Notifications',
                      ),
                      if (widget.hasUnread)
                        Positioned(
                          right: -3,
                          top: -4,
                          child: Container(
                            padding: const EdgeInsets.all(3),
                            decoration: const BoxDecoration(
                              color: Colors.amber,
                              shape: BoxShape.circle,
                            ),
                            child: widget.unreadCount != null
                                ? Text(
                                    widget.unreadCount! > 99
                                        ? '99+'
                                        : widget.unreadCount.toString(),
                                    style: const TextStyle(
                                      color: Colors.black,
                                      fontSize: 9,
                                    ),
                                  )
                                : const SizedBox(width: 4, height: 4),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 4),
                _CircleFadeButton(
                  pressed: _pressedProfile,
                  onPressedChange: (v) => setState(() => _pressedProfile = v),
                  onTap: widget.onProfileTap,
                  child: const _HeaderIcon(
                    icon: Icons.person_outline,
                    label: 'Profile',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CircleFadeButton extends StatelessWidget {
  const _CircleFadeButton({
    required this.pressed,
    required this.onPressedChange,
    required this.child,
    this.onTap,
  });

  final bool pressed;
  final ValueChanged<bool> onPressedChange;
  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => onPressedChange(true),
      onTapUp: (_) => onPressedChange(false),
      onTapCancel: () => onPressedChange(false),
      onTap: onTap,
      child: AnimatedContainer(
        width: 38,
        height: 38,
        alignment: Alignment.center,
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: pressed ? 0.28 : 0.0),
          shape: BoxShape.circle,
        ),
        child: child,
      ),
    );
  }
}

class _HeaderIndicator extends StatelessWidget {
  const _HeaderIndicator({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 34,
      height: 34,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        shape: BoxShape.circle,
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _HeaderIcon extends StatelessWidget {
  const _HeaderIcon({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      child: Icon(icon, size: 23, color: Colors.white),
    );
  }
}
