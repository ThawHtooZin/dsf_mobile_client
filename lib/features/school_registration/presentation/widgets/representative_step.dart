import 'package:dhamma_school_foundation/core/localization/translations.dart';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../domain/entities/school_registration_draft.dart';
import 'registration_field.dart';

class RepresentativeStep extends StatefulWidget {
  const RepresentativeStep({
    super.key,
    required this.draft,
    required this.errors,
    required this.onChange,
    required this.onSignature,
  });
  final SchoolRegistrationDraft draft;
  final Map<String, String> errors;
  final void Function(String, String) onChange;
  final void Function(List<int>, String) onSignature;

  @override
  State<RepresentativeStep> createState() => _RepresentativeStepState();
}

class _RepresentativeStepState extends State<RepresentativeStep> {
  final _signatureFocus = RegistrationInputFocusNode('signatureImage');
  String? imageError;
  bool picking = false;

  @override
  void dispose() {
    _signatureFocus.dispose();
    super.dispose();
  }

  Future<void> pick() async {
    if (picking) return;
    setState(() {
      picking = true;
      imageError = null;
    });
    try {
      final file = await ImagePicker().pickImage(source: ImageSource.gallery);
      if (file == null) return;
      if (await file.length() > 5 * 1024 * 1024) {
        if (mounted) {
          setState(() => imageError = 'ပုံအရွယ်အစား ၅ MB ထက် မကျော်ရပါ။');
        }
        return;
      }
      final bytes = await file.readAsBytes();
      String? extension;
      if (bytes.length >= 3 &&
          bytes[0] == 0xff &&
          bytes[1] == 0xd8 &&
          bytes[2] == 0xff) {
        extension = 'jpg';
      } else if (bytes.length >= 8 &&
          listEquals(bytes.sublist(0, 8), [137, 80, 78, 71, 13, 10, 26, 10])) {
        extension = 'png';
      } else if (bytes.length >= 12 &&
          String.fromCharCodes(bytes.sublist(0, 4)) == 'RIFF' &&
          String.fromCharCodes(bytes.sublist(8, 12)) == 'WEBP') {
        extension = 'webp';
      }
      if (extension == null) {
        if (mounted) {
          setState(
            () => imageError = 'JPG၊ PNG သို့မဟုတ် WebP ပုံကို ရွေးချယ်ပါ။',
          );
        }
        return;
      }
      if (mounted) {
        widget.onSignature(Uint8List.fromList(bytes), 'signature.$extension');
      }
    } catch (_) {
      if (mounted) setState(() => imageError = 'ပုံရွေး၍ မရပါ။ ထပ်ကြိုးစားပါ။');
    } finally {
      if (mounted) setState(() => picking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    watchLocale(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (key, label, optional, phone, lines) in const [
          ('signatoryName', 'ကျောင်းတာဝန်ခံအမည်', false, false, 1),
          ('signatoryRole', 'ရာထူး', true, false, 1),
          ('schoolAddress', 'ကျောင်းလိပ်စာ', false, false, 3),
          ('phone', 'ဖုန်းနံပါတ်', false, true, 1),
        ])
          RegistrationField(
            key: ValueKey(key),
            field: key,
            label: label,
            value: widget.draft.get(key),
            optional: optional,
            phone: phone,
            lines: lines,
            error: widget.errors[key],
            onChanged: (value) => widget.onChange(key, value),
          ),
        Text(tr("လက်မှတ်ပုံ"), style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        if (widget.draft.signatureBytes != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Image.memory(
              Uint8List.fromList(widget.draft.signatureBytes!),
              height: 120,
              fit: BoxFit.contain,
            ),
          ),
        OutlinedButton.icon(
          focusNode: _signatureFocus,
          onPressed: picking ? null : pick,
          icon: const Icon(Icons.photo_library_outlined),
          label: Text(
            widget.draft.signatureBytes == null
                ? tr("ပုံရွေးချယ်ရန်")
                : tr("ပုံပြောင်းရန်"),
          ),
        ),
        if (imageError ?? widget.errors['signatureImage'] case final error?)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              localizedValidationError(error) ?? '',
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
      ],
    );
  }
}
