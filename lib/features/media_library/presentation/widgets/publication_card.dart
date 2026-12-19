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
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 76,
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
            ),
            const SizedBox(width: DsfSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    publication.title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  if (publication.publicationDate case final date?)
                    Text(
                      displayDate(context, date),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  if (publication.summary case final summary?)
                    Padding(
                      padding: const EdgeInsets.only(top: DsfSpacing.xs),
                      child: Text(summary),
                    ),
                  Wrap(
                    spacing: DsfSpacing.sm,
                    children: [
                      TextButton.icon(
                        onPressed: onRead,
                        icon: const Icon(Icons.menu_book_outlined),
                        label: Text(tr("Read")),
                      ),
                      TextButton.icon(
                        onPressed: onDownload,
                        icon: const Icon(Icons.download_outlined),
                        label: Text(tr("Download")),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CoverPlaceholder extends StatelessWidget {
  const _CoverPlaceholder();

  @override
  Widget build(BuildContext context) {
    watchLocale(context);
    return const ColoredBox(
      color: DsfColors.background,
      child: Center(child: Icon(Icons.menu_book_outlined)),
    );
  }
}
