import 'package:dhamma_school_foundation/core/localization/translations.dart';
import 'package:dhamma_school_foundation/core/navigation/page_back.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_client.dart';
import '../providers/notification_provider.dart';
import '../widgets/certificate_actions.dart';
import '../widgets/notification_tile.dart';

class NotificationDetailPage extends ConsumerStatefulWidget {
  const NotificationDetailPage({super.key, required this.id});
  final String id;
  @override
  ConsumerState<NotificationDetailPage> createState() =>
      _NotificationDetailPageState();
}

class _NotificationDetailPageState
    extends ConsumerState<NotificationDetailPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(notificationInboxProvider.notifier).markRead(widget.id);
      }
    });
  }

  Future<void> refreshNotice() async {
    final controller = ref.read(notificationInboxProvider.notifier);
    if (ref.read(notificationInboxProvider).loading) return;
    await controller.refresh();
    while (mounted) {
      final state = ref.read(notificationInboxProvider);
      if (state.items.any((n) => n.id == widget.id) ||
          state.error != null ||
          state.page >= state.lastPage) {
        break;
      }
      if (state.loading || state.loadingMore) return;
      await controller.loadMore();
    }
    if (mounted) await controller.markRead(widget.id);
  }

  @override
  Widget build(BuildContext context) {
    watchLocale(context);
    final state = ref.watch(notificationInboxProvider);
    final notice = state.items.where((n) => n.id == widget.id).firstOrNull;
    final origin = ref.watch(apiConfigProvider).apiBaseUrl;
    return PageBackScope(
      fallback: '/notifications',
      child: Scaffold(
        appBar: AppBar(
          leading: const PageBackButton(fallback: '/notifications'),
          title: Text(tr("အသိပေးချက်")),
        ),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            if (notice == null) ...[
              Text(tr("အသိပေးချက် မရရှိနိုင်ပါ။")),
              TextButton(
                onPressed: refreshNotice,
                child: Text(tr("ပြန်လည်ရယူရန်")),
              ),
            ] else ...[
              Text(
                tr(noticeTitle(notice)),
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                MaterialLocalizations.of(
                  context,
                ).formatFullDate(notice.createdAt.toLocal()),
              ),
              if (notice.donationId != null)
                Text('${tr('လှူဒါန်းမှု အမှတ်စဉ်')}: ${notice.donationId}'),
              const SizedBox(height: 20),
              if (notice.isPending) Text(tr("ငွေပေးချေမှုကို စစ်ဆေးနေပါသည်။")),
              if (notice.isApproved)
                Text(tr("ကျေးဇူးတင်ပါသည်။ လှူဒါန်းမှုကို အတည်ပြုပြီးပါပြီ။")),
              if (notice.isRejected) ...[
                Text(tr("လှူဒါန်းမှုကို အတည်ပြု၍ မရပါ။")),
                if (notice.reason != null) Text(notice.reason!),
              ],
              if (notice.isPending && notice.slipUrl != null)
                OutlinedButton(
                  onPressed: () =>
                      openNoticeLink(context, notice.slipUrl, origin),
                  child: Text(tr("တင်သွင်းထားသော ပြေစာကြည့်ရန်")),
                ),
              if (notice.isApproved) ...[
                const SizedBox(height: 20),
                CertificateActions(notice: notice, origin: origin),
                TextButton(
                  onPressed: refreshNotice,
                  child: Text(tr("ဂုဏ်ပြုလွှာလင့်ခ် ပြန်ရယူရန်")),
                ),
              ],
              if (state.error == 'read' || state.error == 'auth') ...[
                Text(tr("ဖတ်ပြီးအဖြစ် မှတ်သား၍ မရပါ။")),
                TextButton(
                  onPressed: () => ref
                      .read(notificationInboxProvider.notifier)
                      .markRead(widget.id),
                  child: Text(tr("ထပ်ကြိုးစားရန်")),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
