import 'package:dhamma_school_foundation/core/localization/translations.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/dsf_theme.dart';

class RegistrationInputFocusNode extends FocusNode {
  RegistrationInputFocusNode(this.field);

  final String field;
}

class RegistrationField extends StatefulWidget {
  const RegistrationField({
    super.key,
    required this.field,
    required this.label,
    required this.value,
    required this.onChanged,
    this.error,
    this.number = false,
    this.phone = false,
    this.lines = 1,
    this.optional = false,
    this.last = false,
  });

  final String field;
  final String label;
  final String value;
  final ValueChanged<String> onChanged;
  final String? error;
  final bool number;
  final bool phone;
  final int lines;
  final bool optional;
  final bool last;

  @override
  State<RegistrationField> createState() => _RegistrationFieldState();
}

class _RegistrationFieldState extends State<RegistrationField> {
  late final _focusNode = RegistrationInputFocusNode(widget.field);

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    watchLocale(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            localized(context, widget.label),
            style: const TextStyle(
              color: DsfColors.text,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (widget.optional)
            Text(
              tr("မဖြည့်လည်းရသည်"),
              style: TextStyle(
                color: DsfColors.mutedText,
                fontSize: DsfTypography.caption,
              ),
            ),
          const SizedBox(height: 8),
          Semantics(
            label: localized(context, widget.label),
            child: TextFormField(
              focusNode: _focusNode,
              initialValue: widget.value,
              onChanged: widget.onChanged,
              keyboardType: widget.number
                  ? TextInputType.number
                  : widget.phone
                  ? TextInputType.phone
                  : widget.lines > 1
                  ? TextInputType.multiline
                  : TextInputType.text,
              textInputAction: widget.lines > 1
                  ? TextInputAction.newline
                  : widget.last
                  ? TextInputAction.done
                  : TextInputAction.next,
              maxLines: widget.lines,
              decoration: InputDecoration(
                border: const OutlineInputBorder(),
                filled: true,
                fillColor: Theme.of(context).colorScheme.surface,
                errorText: widget.error == null
                    ? null
                    : localizedValidationError(widget.error),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
