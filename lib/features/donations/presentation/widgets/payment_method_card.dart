import 'package:dhamma_school_foundation/core/localization/translations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../domain/entities/donation_models.dart';

class PaymentMethodCard extends StatelessWidget {
  const PaymentMethodCard({
    super.key,
    required this.method,
    required this.selected,
    required this.onSelect,
  });
  final DonationMethod method;
  final bool selected;
  final VoidCallback? onSelect;

  @override
  Widget build(BuildContext context) {
    watchLocale(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: method.available ? onSelect : null,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Icon(
                selected
                    ? Icons.radio_button_checked
                    : Icons.radio_button_unchecked,
                color: selected ? Theme.of(context).colorScheme.primary : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      method.name,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    if (method.accountName != null) Text(method.accountName!),
                    if (method.phone != null) SelectableText(method.phone!),
                    if (!method.available)
                      Text(tr("အကောင့်အချက်အလက် မပြည့်စုံပါ။")),
                  ],
                ),
              ),
              if (method.phone != null && method.phone!.isNotEmpty)
                IconButton(
                  tooltip: tr("နံပါတ်ကူးရန်"),
                  icon: const Icon(Icons.copy_outlined),
                  onPressed: () async {
                    try {
                      await Clipboard.setData(
                        ClipboardData(text: method.phone!),
                      );
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(tr("နံပါတ်ကို ကူးယူပြီးပါပြီ။")),
                          ),
                        );
                      }
                    } catch (_) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(tr("ကူးယူ၍ မရပါ။"))),
                        );
                      }
                    }
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}
