import 'package:dhamma_school_foundation/core/localization/translations.dart';
import 'package:flutter/material.dart';

import '../../domain/entities/notification_models.dart';

String noticeTitle(DonationNotice notice) {
  if (notice.isApproved) {
    return 'လှူဒါန်းမှု အတည်ပြုပြီး';
  }
  if (notice.isPending) {
    return 'လှူဒါန်းမှု တင်သွင်းပြီး';
  }
  if (notice.isRejected) {
    return 'လှူဒါန်းမှု ငြင်းပယ်ခံရ';
  }
  return 'အသိပေးချက်';
}

class NotificationTile extends StatelessWidget {
  const NotificationTile({
    super.key,
    required this.notice,
    required this.onTap,
  });
  final DonationNotice notice;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    watchLocale(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      color: notice.unread
          ? Theme.of(
              context,
            ).colorScheme.primaryContainer.withValues(alpha: 0.35)
          : null,
      child: ListTile(
        onTap: onTap,
        leading: Icon(
          notice.isApproved
              ? Icons.verified_outlined
              : Icons.notifications_outlined,
        ),
        title: Text(
          localized(context, noticeTitle(notice)),
          style: TextStyle(
            fontWeight: notice.unread ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        subtitle: Text(
          MaterialLocalizations.of(
            context,
          ).formatMediumDate(notice.createdAt.toLocal()),
        ),
        trailing: notice.unread
            ? const Icon(Icons.circle, size: 10, color: Colors.green)
            : const Icon(Icons.chevron_right),
      ),
    );
  }
}
