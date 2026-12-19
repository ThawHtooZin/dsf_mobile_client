import 'package:dhamma_school_foundation/core/localization/translations.dart';
import 'package:flutter/material.dart';

import '../../domain/entities/school_registration_draft.dart';
import 'class_record_card.dart';

class ClassRecordsStep extends StatelessWidget {
  const ClassRecordsStep({
    super.key,
    required this.rows,
    required this.errors,
    required this.onChange,
    required this.onAdd,
    required this.onRemove,
  });
  final List<ClassRecord> rows;
  final Map<String, String> errors;
  final void Function(int, String, String) onChange;
  final VoidCallback onAdd;
  final ValueChanged<int> onRemove;

  @override
  Widget build(BuildContext context) {
    watchLocale(context);
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      itemCount: rows.length + 1,
      findChildIndexCallback: (key) {
        final index = rows.indexWhere((row) => ObjectKey(row.id) == key);
        return index < 0 ? null : index;
      },
      itemBuilder: (context, i) {
        if (i == rows.length) {
          return OutlinedButton.icon(
            onPressed: rows.length >= 100 ? null : onAdd,
            icon: const Icon(Icons.add),
            label: Text(trFormat("အတန်းထပ်ထည့်ရန် ({p0}/100)", [rows.length])),
          );
        }
        return ClassRecordCard(
          key: ObjectKey(rows[i].id),
          index: i,
          record: rows[i],
          errors: {
            for (final e in errors.entries)
              if (e.key.startsWith('rows.$i.')) e.key.split('.').last: e.value,
          },
          onChange: (key, value) => onChange(i, key, value),
          onRemove: rows.length > 1 ? () => onRemove(i) : null,
        );
      },
    );
  }
}
