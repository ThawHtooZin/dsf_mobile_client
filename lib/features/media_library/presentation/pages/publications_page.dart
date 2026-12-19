import 'package:dhamma_school_foundation/core/navigation/page_links.dart';
import 'package:dhamma_school_foundation/core/localization/translations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/dsf_theme.dart';
import '../../../public_content/presentation/widgets/public_content_state_widgets.dart';
import '../../domain/entities/media_models.dart';
import '../providers/media_providers.dart';
import '../widgets/media_collection_view.dart';
import '../widgets/pdf_download.dart';
import '../widgets/publication_card.dart';

class PublicationsPage extends ConsumerWidget {
  const PublicationsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    watchLocale(context);
    final repository = ref.watch(mediaRepositoryProvider);
    return PublicContentScaffold(
      title: tr("Magazines & Journals"),
      titleMaxLines: 2,
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: MediaCollectionView<Publication>(
            loadPage: repository.publications,
            emptyMessage: tr("No publications yet."),
            buildItems: (context, items) => [
              for (final journal in [false, true]) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: DsfSpacing.md),
                  child: Text(
                    journal
                        ? tr("Published journals")
                        : tr("Published magazines"),
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                if (!items.any((item) => item.isJournal == journal))
                  Padding(
                    padding: EdgeInsets.only(bottom: DsfSpacing.md),
                    child: Text(tr("No entries in this section so far.")),
                  ),
                for (final item in items.where(
                  (item) => item.isJournal == journal,
                ))
                  Padding(
                    padding: const EdgeInsets.only(bottom: DsfSpacing.sm),
                    child: PublicationCard(
                      publication: item,
                      onRead: item.previewUrl == null
                          ? null
                          : () => PageLinks.open(
                              context,
                              '/media/publications/read',
                              extra: item,
                            ),
                      onDownload: item.downloadUrl == null
                          ? null
                          : () => sharePublication(context, item),
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
