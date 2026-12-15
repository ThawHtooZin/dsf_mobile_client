import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/dsf_theme.dart';
import '../widgets/training_scaffold.dart';

class TotInfoPage extends StatelessWidget {
  const TotInfoPage({super.key});

  @override
  Widget build(BuildContext context) {
    return TrainingScaffold(
      title: 'ToT',
      backPath: '/more',
      body: ListView(
        padding: const EdgeInsets.all(DsfSpacing.md),
        children: [
          Text(
            'Training collections',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: DsfSpacing.sm),
          for (final section in const [
            ('Primary School', 'primary'),
            ('Middle School', 'middle'),
            ('High School', 'high'),
          ])
            Card(
              child: ListTile(
                leading: const Icon(
                  Icons.school_outlined,
                  color: DsfColors.primary,
                ),
                title: Text(section.$1),
                subtitle: const Text('Student teaching videos'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push(
                  '/training/student-videos?section=${section.$2}',
                ),
              ),
            ),
          Card(
            child: ListTile(
              leading: const Icon(
                Icons.play_lesson_outlined,
                color: DsfColors.primary,
              ),
              title: const Text('Teacher Training Videos'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/training/teacher-videos'),
            ),
          ),
        ],
      ),
    );
  }
}
