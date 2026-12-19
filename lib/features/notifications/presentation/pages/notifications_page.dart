import 'package:dhamma_school_foundation/core/navigation/page_links.dart';
import 'package:dhamma_school_foundation/core/navigation/page_back.dart';
import 'package:dhamma_school_foundation/core/localization/translations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/notification_provider.dart';
import '../widgets/notification_tile.dart';

class NotificationsPage extends ConsumerStatefulWidget {
  const NotificationsPage({super.key});
  @override
  ConsumerState<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends ConsumerState<NotificationsPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(notificationInboxProvider.notifier).refresh();
    });
  }

  @override
  Widget build(BuildContext context) {
    watchLocale(context);
    final state = ref.watch(notificationInboxProvider);
    final controller = ref.read(notificationInboxProvider.notifier);
    return PageBackScope(
      fallback: '/home',
      child: Scaffold(
        appBar: AppBar(
          leading: const PageBackButton(fallback: '/home'),
          title: Text(tr("အသိပေးချက်များ")),
        ),
        body: state.userId == null
            ? Center(
                child: FilledButton(
                  onPressed: () =>
                      PageLinks.open(context, '/sign-in?next=%2Fnotifications'),
                  child: Text(tr("အသိပေးချက်များကြည့်ရန် အကောင့်ဝင်ပါ")),
                ),
              )
            : RefreshIndicator(
                onRefresh: controller.refresh,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(16),
                  children: [
                    if (state.loading && state.items.isEmpty)
                      const Center(child: CircularProgressIndicator()),
                    if (state.error != null) ...[
                      Text(
                        state.error == 'auth'
                            ? tr("အကောင့်ဝင်ချိန် ကုန်ဆုံးပါပြီ။")
                            : tr("အသိပေးချက်များ ရယူ၍ မရပါ။"),
                      ),
                      TextButton(
                        onPressed: state.error == 'auth'
                            ? () => PageLinks.open(
                                context,
                                '/sign-in?next=%2Fnotifications',
                              )
                            : () => state.error == 'loadMore'
                                  ? controller.loadMore()
                                  : controller.refresh(),
                        child: Text(
                          state.error == 'auth'
                              ? tr("အကောင့်ဝင်ရန်")
                              : tr("ထပ်ကြိုးစားရန်"),
                        ),
                      ),
                    ],
                    if (!state.loading &&
                        state.items.isEmpty &&
                        state.error == null)
                      Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(tr("အသိပေးချက် မရှိသေးပါ။")),
                      ),
                    for (final notice in state.items)
                      NotificationTile(
                        notice: notice,
                        onTap: () => PageLinks.open(
                          context,
                          '/notifications/${Uri.encodeComponent(notice.id)}',
                        ),
                      ),
                    if (state.page < state.lastPage)
                      OutlinedButton(
                        onPressed: state.loadingMore || state.loading
                            ? null
                            : controller.loadMore,
                        child: state.loadingMore
                            ? const CircularProgressIndicator()
                            : Text(tr("အသိပေးချက်အဟောင်းများ ရယူရန်")),
                      ),
                  ],
                ),
              ),
      ),
    );
  }
}
