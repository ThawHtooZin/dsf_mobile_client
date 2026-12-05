import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

class SelectedPaymentSlip {
  const SelectedPaymentSlip({required this.bytes, required this.fileName});

  final Uint8List bytes;
  final String fileName;
}

abstract interface class PaymentSlipPicker {
  Future<SelectedPaymentSlip?> pickImage();
}

final paymentSlipPickerProvider = Provider<PaymentSlipPicker>(
  (ref) => DevicePaymentSlipPicker(ImagePicker()),
);

class DevicePaymentSlipPicker implements PaymentSlipPicker {
  const DevicePaymentSlipPicker(this._picker);

  final ImagePicker _picker;

  @override
  Future<SelectedPaymentSlip?> pickImage() async {
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 100,
    );
    if (file == null) {
      return null;
    }

    return SelectedPaymentSlip(
      bytes: await file.readAsBytes(),
      fileName: file.name,
    );
  }
}
