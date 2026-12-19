import 'package:dhamma_school_foundation/core/localization/translations.dart';
import 'package:flutter/material.dart';

import '../../domain/entities/school_registration_draft.dart';
import 'registration_field.dart';

class SchoolDetailsStep extends StatelessWidget {
  const SchoolDetailsStep({
    super.key,
    required this.draft,
    required this.errors,
    required this.onChange,
    required this.onDate,
  });
  final SchoolRegistrationDraft draft;
  final Map<String, String> errors;
  final void Function(String, String) onChange;
  final ValueChanged<DateTime> onDate;

  static const fields = [
    ('schoolName', 'ကျောင်းအမည်', false, false),
    ('village', 'ကျေးရွာ', false, true),
    ('township', 'မြို့နယ်', false, false),
    ('stateRegion', 'တိုင်း / ပြည်နယ်', false, false),
    ('establishedYear', 'တည်ထောင်သည့်နှစ်', false, false),
    ('classCount', 'အတန်းအရေအတွက်', true, false),
    ('studentCount', 'ကျောင်းသား၊ ကျောင်းသူ စုစုပေါင်း', true, false),
  ];

  @override
  Widget build(BuildContext context) {
    watchLocale(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          localized(context, 'ပညာသင်နှစ်  2026 – 2027'),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          icon: const Icon(Icons.calendar_today_outlined),
          label: Text(trFormat("နေ့စွဲ  {p0}", [draft.isoDate])),
          onPressed: () async {
            final date = await showDatePicker(
              context: context,
              initialDate: draft.applicationDate,
              firstDate: DateTime(1900),
              lastDate: DateTime(2100),
            );
            if (date != null) onDate(date);
          },
        ),
        const SizedBox(height: 20),
        for (final (key, label, number, optional) in fields)
          RegistrationField(
            key: ValueKey(key),
            field: key,
            label: label,
            value: draft.get(key),
            number: number,
            optional: optional,
            last: key == 'studentCount',
            error: errors[key],
            onChanged: (value) => onChange(key, value),
          ),
      ],
    );
  }
}
