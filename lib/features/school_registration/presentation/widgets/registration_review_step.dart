import 'package:dhamma_school_foundation/core/localization/translations.dart';
import 'package:flutter/material.dart';

import '../../domain/entities/school_registration_draft.dart';
import 'school_details_step.dart';

class RegistrationReviewStep extends StatelessWidget {
  const RegistrationReviewStep({
    super.key,
    required this.draft,
    required this.onEdit,
  });
  final SchoolRegistrationDraft draft;
  final ValueChanged<int> onEdit;

  Widget section(
    BuildContext context,
    String title,
    int step,
    List<(String, String)> values,
  ) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: colors.primary.withValues(alpha: 0.08),
              border: Border(bottom: BorderSide(color: theme.dividerColor)),
            ),
            child: OverflowBar(
              alignment: MainAxisAlignment.spaceBetween,
              spacing: 12,
              overflowSpacing: 4,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    localized(context, title),
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: colors.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: () => onEdit(step),
                  icon: const Icon(Icons.edit_outlined, size: 16),
                  label: Text(tr("ပြင်ဆင်ရန်")),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (label, value) in values)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tr(label),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w900,
                            decoration: TextDecoration.underline,
                            decorationThickness: 1.5,
                          ),
                        ),
                        Text(value.isEmpty ? '—' : value),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    watchLocale(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        section(context, 'ကျောင်းအချက်အလက်', 0, [
          ('ပညာသင်နှစ်', draft.academicYear),
          ('နေ့စွဲ', draft.isoDate),
          for (final (key, label, _, _) in SchoolDetailsStep.fields)
            (label, draft.get(key)),
        ]),
        section(context, 'တာဝန်ခံအချက်အလက်', 1, [
          ('အမည်', draft.get('signatoryName')),
          ('ရာထူး', draft.get('signatoryRole')),
          ('လိပ်စာ', draft.get('schoolAddress')),
          ('ဖုန်းနံပါတ်', draft.get('phone')),
          ('လက်မှတ်ပုံ', draft.signatureName ?? ''),
        ]),
        for (var i = 0; i < draft.rows.length; i++)
          section(context, trFormat('အတန်း {p0}', [i + 1]), 2, [
            for (final (key, label) in const [
              ('className', 'အတန်းအမည်'),
              ('maleStudentCount', 'ကျားဦးရေ'),
              ('femaleStudentCount', 'မဦးရေ'),
              ('totalStudentCount', 'စုစုပေါင်းဦးရေ'),
              ('teacherName', 'ဆရာအမည်'),
              ('teacherTrainingStatus', 'သင်တန်းဆင်း ဆရာဖြစ် / မဖြစ်'),
              ('remarks', 'မှတ်ချက်'),
            ])
              (label, draft.rows[i].get(key)),
          ]),
      ],
    );
  }
}
