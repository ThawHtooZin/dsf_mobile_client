import 'package:dhamma_school_foundation/core/localization/translations.dart';
import 'package:flutter/material.dart';

import '../../domain/entities/donation_models.dart';

class DonationSuccessDialog extends StatelessWidget {
  const DonationSuccessDialog({super.key, required this.receipt});
  final DonationReceipt receipt;
  @override
  Widget build(BuildContext context) {
    watchLocale(context);
    return AlertDialog(
      icon: const Icon(
        Icons.check_circle_outline,
        color: Colors.green,
        size: 44,
      ),
      title: Text(tr("လှူဒါန်းမှု တင်သွင်းပြီးပါပြီ။")),
      content: Text(
        tr(switch (receipt.status) {
              'approved' => 'ငွေပေးချေမှုကို အတည်ပြုပြီးပါပြီ။ အမှတ်စဉ် #',
              'rejected' => 'ငွေပေးချေမှုကို ငြင်းပယ်ထားပါသည်။ အမှတ်စဉ် #',
              _ => 'ငွေပေးချေမှုကို စစ်ဆေးနေပါသည်။ အမှတ်စဉ် #',
            }) +
            receipt.id.toString(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(tr("ပိတ်ရန်")),
        ),
      ],
    );
  }
}
