import 'package:dhamma_school_foundation/core/localization/translations.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/dsf_theme.dart';
import '../../domain/entities/school_registration_draft.dart';
import 'registration_field.dart';

class ClassRecordCard extends StatefulWidget {
  const ClassRecordCard({
    super.key,
    required this.index,
    required this.record,
    required this.errors,
    required this.onChange,
    this.onRemove,
  });
  final int index;
  final ClassRecord record;
  final Map<String, String> errors;
  final void Function(String, String) onChange;
  final VoidCallback? onRemove;

  @override
  State<ClassRecordCard> createState() => _ClassRecordCardState();
}

class _ClassRecordCardState extends State<ClassRecordCard>
    with AutomaticKeepAliveClientMixin<ClassRecordCard> {
  final _inputScope = FocusScopeNode(
    traversalEdgeBehavior: TraversalEdgeBehavior.parentScope,
  );
  late bool expanded = widget.index == 0 || widget.errors.isNotEmpty;
  @override
  bool get wantKeepAlive => expanded;

  @override
  void dispose() {
    _inputScope.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant ClassRecordCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.errors.isNotEmpty && oldWidget.errors.isEmpty) expanded = true;
  }

  @override
  Widget build(BuildContext context) {
    watchLocale(context);
    super.build(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () => setState(() {
                    expanded = !expanded;
                    updateKeepAlive();
                  }),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.class_outlined,
                          color: DsfColors.primary,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            trFormat("အတန်း {p0}{p1}", [
                              widget.index + 1,
                              widget.record.className.isEmpty
                                  ? ''
                                  : ' · ${widget.record.className}',
                            ]),
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        Icon(expanded ? Icons.expand_less : Icons.expand_more),
                      ],
                    ),
                  ),
                ),
              ),
              if (widget.onRemove != null)
                IconButton(
                  tooltip: trFormat("အတန်း {p0} ဖယ်ရှားရန်", [
                    widget.index + 1,
                  ]),
                  onPressed: widget.onRemove,
                  icon: const Icon(Icons.delete_outline),
                ),
            ],
          ),
          if (expanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: FocusScope(
                node: _inputScope,
                child: Column(
                  children: [
                    for (final (key, label, number, lines) in const [
                      ('className', 'အတန်းအမည်', false, 1),
                      ('maleStudentCount', 'ကျားဦးရေ', true, 1),
                      ('femaleStudentCount', 'မဦးရေ', true, 1),
                      ('totalStudentCount', 'စုစုပေါင်းဦးရေ', true, 1),
                      ('teacherName', 'ဆရာအမည်', false, 1),
                      (
                        'teacherTrainingStatus',
                        'သင်တန်းဆင်း ဆရာဖြစ် / မဖြစ်',
                        false,
                        1,
                      ),
                      ('remarks', 'မှတ်ချက်', false, 2),
                    ])
                      RegistrationField(
                        key: ValueKey(key),
                        field: key,
                        label: label,
                        value: widget.record.get(key),
                        number: number,
                        lines: lines,
                        optional: true,
                        error: widget.errors[key],
                        onChanged: (value) => widget.onChange(key, value),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
