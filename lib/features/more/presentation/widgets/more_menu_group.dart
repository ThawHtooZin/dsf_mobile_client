import 'package:dhamma_school_foundation/core/localization/translations.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/dsf_theme.dart';
import '../models/more_menu_content.dart';

class MoreMenuGroupWidget extends StatelessWidget {
  const MoreMenuGroupWidget({
    required this.group,
    this.onItemSelected,
    super.key,
  });

  final MoreMenuGroup group;
  final ValueChanged<MoreMenuItem>? onItemSelected;

  @override
  Widget build(BuildContext context) {
    watchLocale(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (group.heading case final heading?)
          Padding(
            padding: const EdgeInsets.only(
              left: DsfSpacing.xs,
              bottom: DsfSpacing.sm,
            ),
            child: Text(
              tr(heading),
              style: const TextStyle(
                color: DsfColors.primary,
                fontSize: DsfTypography.label,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.4,
              ),
            ),
          ),
        Container(
          decoration: BoxDecoration(
            color: DsfColors.surface,
            border: Border.all(color: DsfColors.border),
            borderRadius: BorderRadius.circular(DsfRadii.group),
          ),
          padding: const EdgeInsets.symmetric(horizontal: DsfSpacing.md),
          child: Column(
            children: [
              for (var index = 0; index < group.items.length; index++) ...[
                _MoreMenuRow(
                  key: ValueKey(
                    'more-item-${group.id}-${group.items[index].id}',
                  ),
                  item: group.items[index],
                  onTap: group.items[index].routePath == null
                      ? null
                      : () => onItemSelected?.call(group.items[index]),
                ),
                if (index < group.items.length - 1)
                  const Divider(height: 1, color: DsfColors.border),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _MoreMenuRow extends StatelessWidget {
  const _MoreMenuRow({required this.item, this.onTap, super.key});

  final MoreMenuItem item;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    watchLocale(context);
    return Semantics(
      container: true,
      label: tr(item.label),
      button: onTap != null,
      onTap: onTap,
      child: ExcludeSemantics(
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 56),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: DsfSpacing.xs),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: DsfColors.primary.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(DsfRadii.card),
                      ),
                      child: Icon(
                        item.icon,
                        size: 21,
                        color: DsfColors.primary,
                      ),
                    ),
                    const SizedBox(width: DsfSpacing.md),
                    Expanded(
                      child: Text(
                        tr(item.label),
                        style: const TextStyle(
                          color: DsfColors.text,
                          fontSize: DsfTypography.body,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (item.showBadgeDot)
                      const Padding(
                        padding: EdgeInsets.all(6),
                        child: Icon(
                          Icons.circle,
                          size: 9,
                          color: DsfColors.primary,
                        ),
                      ),
                    if (item.badgeCount case final badgeCount?) ...[
                      Container(
                        constraints: const BoxConstraints(minWidth: 18),
                        padding: const EdgeInsets.symmetric(
                          horizontal: DsfSpacing.xs,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEAF2EE),
                          borderRadius: BorderRadius.circular(DsfRadii.pill),
                        ),
                        child: Text(
                          '$badgeCount',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: DsfColors.primary,
                            fontSize: DsfTypography.smallLabel,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: DsfSpacing.xs),
                    ],
                    const Icon(
                      Icons.chevron_right,
                      size: 18,
                      color: DsfColors.mutedText,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
