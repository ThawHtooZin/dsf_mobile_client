import 'package:dhamma_school_foundation/core/localization/translations.dart';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class PaymentSlipPicker extends StatelessWidget {
  const PaymentSlipPicker({
    super.key,
    required this.onPicked,
    this.bytes,
    this.enabled = true,
    this.error,
  });
  final List<int>? bytes;
  final bool enabled;
  final String? error;
  final void Function(List<int>, String) onPicked;

  Future<void> pick(BuildContext context) async {
    try {
      final image = await ImagePicker().pickImage(source: ImageSource.gallery);
      if (image == null) return;
      if (await image.length() > 5 * 1024 * 1024) throw const FormatException();
      final data = await image.readAsBytes();
      String? extension;
      if (data.length >= 3 &&
          data[0] == 255 &&
          data[1] == 216 &&
          data[2] == 255) {
        extension = 'jpg';
      }
      if (data.length >= 8 &&
          data[0] == 137 &&
          data[1] == 80 &&
          data[2] == 78 &&
          data[3] == 71 &&
          data[4] == 13 &&
          data[5] == 10 &&
          data[6] == 26 &&
          data[7] == 10) {
        extension = 'png';
      }
      if (extension == null) throw const FormatException();
      if (context.mounted) onPicked(data, 'payment-slip.$extension');
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              tr("၅ MB အောက် JPG သို့မဟုတ် PNG ပုံကို ရွေးချယ်ပါ။"),
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    watchLocale(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (bytes != null) ...[
          Image.memory(
            Uint8List.fromList(bytes!),
            height: 160,
            fit: BoxFit.contain,
          ),
          const SizedBox(height: 8),
        ],
        OutlinedButton.icon(
          onPressed: enabled ? () => pick(context) : null,
          icon: const Icon(Icons.photo_library_outlined),
          label: Text(
            bytes == null
                ? tr("ငွေလွှဲပြေစာ ရွေးချယ်ရန်")
                : tr("ပြေစာပုံ ပြောင်းရန်"),
          ),
        ),
        if (error != null)
          Text(
            tr(error!),
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
      ],
    );
  }
}
