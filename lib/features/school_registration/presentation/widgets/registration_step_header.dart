import 'package:dhamma_school_foundation/core/localization/translations.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/dsf_theme.dart';

class RegistrationStepHeader extends StatelessWidget {
  const RegistrationStepHeader({super.key, required this.step});
  final int step;
  static const titles = [
    'ကျောင်းအချက်အလက်',
    'တာဝန်ခံအချက်အလက်',
    'အတန်းစာရင်း',
    'ပြန်လည်စစ်ဆေးရန်',
  ];

  @override
  Widget build(BuildContext context) {
    watchLocale(context);
    return Container(
      color: DsfColors.surface,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            trFormat("အဆင့် {p0} / 4", [step + 1]),
            style: const TextStyle(
              color: DsfColors.mutedText,
              fontSize: DsfTypography.label,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            localized(context, titles[step]),
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              for (var i = 0; i < 4; i++) ...[
                if (i > 0) const SizedBox(width: 5),
                Expanded(
                  child: Container(
                    height: 4,
                    decoration: BoxDecoration(
                      color: i <= step ? DsfColors.primary : DsfColors.border,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
