import 'package:dhamma_school_foundation/core/navigation/page_back.dart';
import 'package:dhamma_school_foundation/core/localization/translations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/dsf_theme.dart';
import '../../domain/failures/public_content_failure.dart';
import '../providers/public_content_providers.dart';
import '../widgets/public_content_media_gallery.dart';
import '../widgets/public_content_state_widgets.dart';

class ActivityDetailPage extends ConsumerWidget {
  const ActivityDetailPage({required this.activityId, super.key});

  final int activityId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    watchLocale(context);
    final state = ref.watch(activityProvider(activityId));
    return PublicContentScaffold(
      title: tr("Activity"),
      body: SafeArea(
        top: false,
        child: state.when(
          loading: () => const PublicContentLoading(),
          error: (error, stackTrace) {
            if (error is PublicContentNotFoundFailure) {
              return PublicContentEmpty(
                title: tr("Activity not found"),
                message: tr("This activity is unavailable."),
              );
            }
            return PublicContentError(
              error: error,
              onRetry: () => ref.invalidate(activityProvider(activityId)),
            );
          },
          data: (item) => SingleChildScrollView(
            key: ValueKey('activity-detail-$activityId'),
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
                if (item.createdAt != null) ...[
                  const SizedBox(height: DsfSpacing.sm),
                  Text(
                    displayDate(context, item.createdAt!),
                    style: const TextStyle(
                      color: DsfColors.mutedText,
                      fontSize: DsfTypography.caption,
                    ),
                  ),
                ],
                const SizedBox(height: DsfSpacing.md),
                if (item.media.isNotEmpty)
                  PublicContentMediaGallery(
                    items: item.media,
                    title: item.title,
                  )
                else
                  ColoredBox(
                    color: DsfColors.background,
                    child: AspectRatio(
                      aspectRatio: 16 / 9,
                      child: Center(child: Text(tr("Media unavailable"))),
                    ),
                  ),
                if (item.description.isNotEmpty) ...[
                  const SizedBox(height: DsfSpacing.lg),
                  SelectableText(
                    item.description,
                    style: const TextStyle(
                      color: DsfColors.text,
                      fontSize: DsfTypography.body,
                      height: 1.65,
                    ),
                  ),
                ],
                const SizedBox(height: DsfSpacing.lg),
                OutlinedButton(
                  onPressed: () => PageBack.go(context, '/activities'),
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
