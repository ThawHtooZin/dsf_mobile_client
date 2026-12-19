import 'package:dhamma_school_foundation/core/localization/translations.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/dsf_theme.dart';
import '../../../public_content/presentation/widgets/public_content_image.dart';
import '../../domain/entities/media_models.dart';

class PublicationCard extends StatelessWidget {
  const PublicationCard({
    required this.publication,
    required this.onRead,
    required this.onDownload,
    super.key,
  });

  final Publication publication;
  final VoidCallback? onRead;
  final VoidCallback? onDownload;

  @override
  Widget build(BuildContext context) {
    watchLocale(context);
    final cover = publication.coverUrl;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(DsfSpacing.md),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final scale =
                MediaQuery.textScalerOf(context).scale(DsfTypography.body) /
                DsfTypography.body;
            final stacked = width < 240 * scale;
            final wide = width >= 480 * scale;
            final coverWidth = (width * 0.26)
                .clamp(56.0, wide ? 96.0 : 80.0)
                .clamp(0.0, width)
                .toDouble();
            final image = SizedBox(
              width: coverWidth,
              child: AspectRatio(
                aspectRatio: 2 / 3,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(DsfRadii.card),
                  child: cover == null
                      ? const _CoverPlaceholder()
                      : PublicContentImage(
                          url: cover,
                          errorBuilder: (_, _, _) => const _CoverPlaceholder(),
                        ),
                ),
              ),
            );
            final actions = Wrap(
              spacing: DsfSpacing.sm,
              children: [
                TextButton.icon(
                  onPressed: onRead,
                  icon: const Icon(Icons.menu_book_outlined),
                  label: Text(tr('Read')),
                ),
                TextButton.icon(
                  onPressed: onDownload,
                  icon: const Icon(Icons.download_outlined),
                  label: Text(tr('Download')),
                ),
              ],
            );
            final details = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  publication.title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (publication.publicationDate case final date?)
                  Padding(
                    padding: const EdgeInsets.only(top: DsfSpacing.xs),
                    child: Text(
                      displayDate(context, date),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                if (publication.summary case final summary?)
                  Padding(
                    padding: const EdgeInsets.only(top: DsfSpacing.xs),
                    child: Text(summary),
                  ),
                if (wide) ...[const SizedBox(height: DsfSpacing.xs), actions],
              ],
            );
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (stacked) ...[
                  image,
                  const SizedBox(height: DsfSpacing.sm),
                  details,
                ] else
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      image,
                      const SizedBox(width: DsfSpacing.md),
                      Expanded(child: details),
                    ],
                  ),
                if (!wide) ...[const SizedBox(height: DsfSpacing.xs), actions],
              ],
            );
          },
        ),
      ),
    );
  }
}

class _CoverPlaceholder extends StatelessWidget {
  const _CoverPlaceholder();

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: DsfColors.background,
      child: Center(child: Icon(Icons.menu_book_outlined)),
    );
  }
}
