import 'package:dsf_mobile_client/core/localization/translations.dart';
import 'package:dsf_mobile_client/core/localization/language_selector.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/dsf_theme.dart';
import '../../../../shared/widgets/dsf_asset_image.dart';

class HomeHeader extends StatefulWidget {
  const HomeHeader({
    super.key,
    this.onNotificationsTap,
    this.unreadCount,
    this.hasUnread = false,
  });

  final VoidCallback? onNotificationsTap;
  final int? unreadCount;
  final bool hasUnread;

  @override
  State<HomeHeader> createState() => _HomeHeaderState();
}

class _HomeHeaderState extends State<HomeHeader> {
  bool _pressedNotifications = false;

  @override
  Widget build(BuildContext context) {
    watchLocale(context);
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
                DsfAssetImage(
                  assetName: 'assets/images/dhammaschoollogo.png',
                  width: 56,
                  height: 56,
                  fit: BoxFit.contain,
                  semanticLabel: tr("Dhamma School Foundation logo"),
                ),
                const SizedBox(width: DsfSpacing.sm),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: DsfSpacing.md),
                    child: Text(
                      TranslationRuntime.locale.languageCode == 'en'
                          ? 'Dhamma School Foundation (Baho)'
                          : tr('ဓမ္မစကူးလ်\nဖောင်ဒေးရှင်း(ဗဟိုရုံး)'),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: DsfTypography.label,
                        fontWeight: FontWeight.w700,
                        height: 1.25,
                      ),
                    ),
                  ),
                ),
                _CircleFadeButton(
                  pressed: _pressedNotifications,
                  onPressedChange: (v) =>
                      setState(() => _pressedNotifications = v),
                  onTap: widget.onNotificationsTap,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      _HeaderIcon(
                        icon: Icons.notifications_none_outlined,
                        label: tr("Notifications"),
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
                                      fontSize: DsfTypography.smallLabel,
                                    ),
                                  )
                                : const SizedBox(width: 4, height: 4),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 4),
                const LanguageAction(color: Colors.white),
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
    watchLocale(context);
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

class _HeaderIcon extends StatelessWidget {
  const _HeaderIcon({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    watchLocale(context);
    return Semantics(
      label: label,
      child: Icon(icon, size: 23, color: Colors.white),
    );
  }
}
