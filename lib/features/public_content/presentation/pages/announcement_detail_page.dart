import 'package:dhamma_school_foundation/core/navigation/page_back.dart';
import 'package:dhamma_school_foundation/core/localization/translations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/dsf_theme.dart';
import '../../domain/failures/public_content_failure.dart';
import '../providers/public_content_providers.dart';
import '../widgets/public_content_media_gallery.dart';
import '../widgets/public_content_state_widgets.dart';

class AnnouncementDetailPage extends ConsumerWidget {
  const AnnouncementDetailPage({required this.announcementId, super.key});

  final int announcementId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    watchLocale(context);
    final state = ref.watch(announcementProvider(announcementId));
    return PublicContentScaffold(
      title: tr("Announcement"),
      body: SafeArea(
        top: false,
        child: state.when(
          loading: () => const PublicContentLoading(),
          error: (error, stackTrace) {
            if (error is PublicContentNotFoundFailure) {
              return PublicContentEmpty(
                title: tr("Announcement not found"),
                message: tr("This announcement is unavailable."),
              );
            }
            return PublicContentError(
              error: error,
              onRetry: () =>
                  ref.invalidate(announcementProvider(announcementId)),
            );
          },
          data: (item) => SingleChildScrollView(
            key: ValueKey('announcement-detail-$announcementId'),
            padding: const EdgeInsets.all(DsfSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  item.title,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: DsfColors.text,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (item.publishAt != null || item.createdAt != null) ...[
                  const SizedBox(height: DsfSpacing.sm),
                  Text(
                    displayDate(context, (item.publishAt ?? item.createdAt)!),
                    style: const TextStyle(
                      color: DsfColors.mutedText,
                      fontSize: DsfTypography.caption,
                    ),
                  ),
                ],
                if (item.media.isNotEmpty) ...[
                  const SizedBox(height: DsfSpacing.md),
                  PublicContentMediaGallery(
                    items: item.media,
                    title: item.title,
                  ),
                ],
                const SizedBox(height: DsfSpacing.lg),
                SelectableText(
                  item.content,
                  style: const TextStyle(
                    color: DsfColors.text,
                    fontSize: DsfTypography.body,
                    height: 1.65,
                  ),
                ),
                const SizedBox(height: DsfSpacing.lg),
                OutlinedButton(
                  onPressed: () => PageBack.go(context, '/announcements'),
                  child: Text(tr("Return to list")),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
