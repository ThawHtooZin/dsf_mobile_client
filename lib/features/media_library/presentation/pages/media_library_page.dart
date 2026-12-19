import 'package:dhamma_school_foundation/core/navigation/page_links.dart';
import 'package:dhamma_school_foundation/core/localization/translations.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/dsf_theme.dart';
import '../../../public_content/presentation/widgets/public_content_state_widgets.dart';

class MediaLibraryPage extends StatelessWidget {
  const MediaLibraryPage({super.key});

  @override
  Widget build(BuildContext context) {
    watchLocale(context);
    return PublicContentScaffold(
      title: tr("Media"),
      body: ListView(
        padding: const EdgeInsets.all(DsfSpacing.md),
        children: [
          for (final item in const [
            (
              'Magazines & Journals',
              'Read published issues',
              Icons.menu_book_outlined,
              '/media/publications',
            ),
            (
              'Songs by Grade',
              'Listen to grade recordings',
              Icons.library_music_outlined,
              '/media/grade-songs',
            ),
            (
              'Dhamma School Songs',
              'Watch school song videos',
              Icons.music_video_outlined,
              '/media/dhamma-songs',
            ),
          ])
            Card(
              child: ListTile(
                leading: Icon(item.$3, color: DsfColors.primary),
                title: Text(tr(item.$1)),
                subtitle: Text(tr(item.$2)),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => PageLinks.open(context, item.$4),
              ),
            ),
        ],
      ),
    );
  }
}
