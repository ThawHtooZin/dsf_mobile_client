import 'package:dhamma_school_foundation/core/navigation/page_links.dart';
import 'package:dhamma_school_foundation/core/localization/translations.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/dsf_theme.dart';
import '../widgets/training_scaffold.dart';

class TotInfoPage extends StatelessWidget {
  const TotInfoPage({super.key});

  @override
  Widget build(BuildContext context) {
    watchLocale(context);
    return TrainingScaffold(
      title: tr("ToT"),
      backPath: '/more',
      body: ListView(
        padding: const EdgeInsets.all(DsfSpacing.md),
        children: [
          Text(
            tr("Training collections"),
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: DsfSpacing.sm),
          for (final choice in const [
            (
              'Student Teaching Videos',
              '',
              Icons.school_outlined,
              '/training/student-videos',
            ),
            (
              'Teacher Training Videos',
              '',
              Icons.play_lesson_outlined,
              '/training/teacher-videos',
            ),
          ])
            Card(
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: DsfSpacing.md,
                  vertical: DsfSpacing.sm,
                ),
                leading: Icon(choice.$3, color: DsfColors.primary),
                title: Text(tr(choice.$1)),
                subtitle: choice.$2.isEmpty ? null : Text(tr(choice.$2)),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => PageLinks.open(context, choice.$4),
              ),
            ),
        ],
      ),
    );
  }
}
