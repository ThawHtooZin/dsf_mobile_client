import 'package:dhamma_school_foundation/core/navigation/page_links.dart';
import 'package:dhamma_school_foundation/core/navigation/page_back.dart';
import 'package:dhamma_school_foundation/core/localization/locale_provider.dart';
import 'package:dhamma_school_foundation/core/localization/translations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_state_provider.dart';
import '../providers/donation_provider.dart';
import '../widgets/donation_success_dialog.dart';
import '../widgets/payment_method_card.dart';
import '../widgets/payment_slip_picker.dart';

class DonatePage extends ConsumerWidget {
  const DonatePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    watchLocale(context);
    final state = ref.watch(donationProvider);
    final controller = ref.read(donationProvider.notifier);
    final methods = ref.watch(donationMethodsProvider);
    final user = ref.watch(authStateProvider).asData?.value;
    final draft = state.draft;
    final editable = !state.busy && !state.uncertain;
    ref.listen(donationProvider, (previous, next) {
      if (next.receipt != null && previous?.receipt != next.receipt) {
        WidgetsBinding.instance.addPostFrameCallback((_) async {
          if (!context.mounted) return;
          await showDialog<void>(
            context: context,
            builder: (_) => DonationSuccessDialog(receipt: next.receipt!),
          );
          if (context.mounted) controller.clear();
        });
      }
    });
    String? error(String field, String serverField) {
      if (state.errors.containsKey(field) ||
          state.errors.containsKey(serverField)) {
        final messages = TranslationRuntime.messages;
        return switch (field) {
          'phone' => messages.enterValidPhoneNumber,
          'amount' => messages.enterPositiveWholeAmount,
          'method' => messages.selectPaymentMethod,
          'slip' => messages.uploadPaymentSlip,
          _ => messages.checkThisInformation,
        };
      }
      return null;
    }

    return PageBackScope(
      fallback: '/more',
      child: Scaffold(
        appBar: AppBar(
          leading: const PageBackButton(fallback: '/more'),
          title: Text(tr("လှူဒါန်းရန်")),
        ),
        body: ListView(
          key: ValueKey(controller.formRevision),
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              tr("ဓမ္မပညာရေးကို ပံ့ပိုးလှူဒါန်းပါ"),
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              tr(
                "ရရှိနိုင်သော အကောင့်သို့ ငွေလွှဲပြီး စစ်ဆေးရန် ငွေလွှဲပြေစာကို တင်ပါ။",
              ),
            ),
            const SizedBox(height: 24),
            Text(
              tr("ငွေပေးချေမှု နည်းလမ်းများ"),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            methods.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => OutlinedButton(
                onPressed: () => ref.invalidate(donationMethodsProvider),
                child: Text(tr("မရရှိပါ။ ထပ်ကြိုးစားရန်")),
              ),
              data: (items) => items.isEmpty
                  ? Text(tr("ငွေပေးချေမှု နည်းလမ်း မရှိသေးပါ။"))
                  : Column(
                      children: [
                        for (final method in items)
                          PaymentMethodCard(
                            method: method,
                            selected: draft.methodId == method.id,
                            onSelect: editable
                                ? () => controller.edit(methodId: method.id)
                                : null,
                          ),
                      ],
                    ),
            ),
            if (error('method', 'payment_method_id') != null)
              Text(
                error('method', 'payment_method_id')!,
                style: const TextStyle(color: Colors.red),
              ),
            const SizedBox(height: 24),
            Text(
              tr("လှူဒါန်းမှု အချက်အလက်"),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: draft.name,
              enabled: editable,
              decoration: InputDecoration(
                labelText: tr("အလှူရှင်အမည်"),
                errorText: error('name', 'donor_name'),
              ),
              onChanged: (v) => controller.edit(name: v),
            ),
            const SizedBox(height: 14),
            Text(tr("အကောင့် အီးမေးလ်")),
            Text(user?.email ?? tr("အီးမေးလ်အသုံးပြုရန် အကောင့်ဝင်ပါ။")),
            const SizedBox(height: 14),
            TextFormField(
              initialValue: draft.phone,
              enabled: editable,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: tr("ဖုန်းနံပါတ် (မဖြည့်လည်းရသည်)"),
                errorText: error('phone', 'phone'),
              ),
              onChanged: (v) => controller.edit(phone: v),
            ),
            const SizedBox(height: 14),
            TextFormField(
              initialValue: draft.amount,
              enabled: editable,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: tr("လှူဒါန်းငွေ (ကျပ်)"),
                errorText: error('amount', 'amount'),
              ),
              onChanged: (v) => controller.edit(amount: v),
            ),
            const SizedBox(height: 14),
            TextFormField(
              initialValue: draft.message,
              enabled: editable,
              maxLines: 3,
              keyboardType: TextInputType.multiline,
              decoration: InputDecoration(
                labelText: tr("မှတ်ချက် (မဖြည့်လည်းရသည်)"),
                errorText: error('message', 'message'),
              ),
              onChanged: (v) => controller.edit(message: v),
            ),
            const SizedBox(height: 20),
            Text(tr("ငွေလွှဲပြေစာ · JPG သို့မဟုတ် PNG၊ ၅ MB အထိ")),
            const SizedBox(height: 8),
            PaymentSlipPicker(
              bytes: draft.slipBytes,
              enabled: editable,
              error: error('slip', 'payment_slip'),
              onPicked: (bytes, name) =>
                  controller.edit(slipBytes: bytes, slipName: name),
            ),
            if (state.status != null || state.uncertain) ...[
              const SizedBox(height: 14),
              Text(
                state.uncertain
                    ? tr(
                        "ရလဒ်ကို အတည်မပြုနိုင်ပါ။ မူလတောင်းဆိုမှုကို ထပ်ကြိုးစားပါ သို့မဟုတ် အသိပေးချက်များကို စစ်ဆေးပါ။",
                      )
                    : tr(switch (state.status) {
                        401 || 419 => 'ဆက်လက်လုပ်ဆောင်ရန် အကောင့်ပြန်ဝင်ပါ။',
                        409 =>
                          'တောင်းဆိုမှု မကိုက်ညီပါ။ အသိပေးချက်များကို စစ်ဆေးပါ။',
                        429 =>
                          'တောင်းဆိုမှုများနေပါသည်။ ခဏစောင့်ပြီး ထပ်ကြိုးစားပါ။',
                        503 => 'ငွေပေးချေမှု နည်းလမ်း မရရှိနိုင်ပါ။',
                        422 => 'အမှတ်အသားပြထားသော အချက်အလက်များကို စစ်ဆေးပါ။',
                        _ => 'တင်သွင်း၍ မရပါ။ ထပ်ကြိုးစားပါ။',
                      }),
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
              if (state.status == 409 && !state.uncertain)
                TextButton(
                  onPressed: controller.clear,
                  child: Text(tr("အသစ်စတင်ရန်")),
                ),
            ],
            const SizedBox(height: 20),
            if (user == null || state.status == 401 || state.status == 419) ...[
              FilledButton(
                onPressed: () =>
                    PageLinks.open(context, '/sign-in?next=%2Fdonate'),
                child: Text(tr("အကောင့်ဝင်၍ ဆက်ရန်")),
              ),
              if (user == null)
                TextButton(
                  onPressed: () =>
                      PageLinks.open(context, '/register?next=%2Fdonate'),
                  child: Text(tr("အကောင့်ဖွင့်ရန်")),
                ),
            ] else
              FilledButton(
                onPressed:
                    state.busy || (!state.uncertain && methods.asData == null)
                    ? null
                    : () => controller.submit(
                        methods.asData?.value ?? const [],
                        ref.read(localeProvider).languageCode,
                      ),
                child: state.busy
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(
                        state.uncertain
                            ? tr("မူလတောင်းဆိုမှု ထပ်ကြိုးစားရန်")
                            : tr("လှူဒါန်းမှု တင်သွင်းရန်"),
                      ),
              ),
          ],
        ),
      ),
    );
  }
}
