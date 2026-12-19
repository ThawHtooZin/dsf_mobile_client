import 'package:dhamma_school_foundation/core/navigation/page_links.dart';
import 'package:dhamma_school_foundation/core/localization/translations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/dsf_theme.dart';
import '../../domain/entities/training_models.dart';
import '../../domain/failures/public_content_failure.dart';
import '../providers/public_content_providers.dart';
import '../widgets/public_content_image.dart';
import '../widgets/public_content_state_widgets.dart';
import '../widgets/training_scaffold.dart';

const trainingSections = <(String, String)>[
  ('primary', 'Primary'),
  ('middle', 'Middle'),
  ('high', 'High School'),
];

class TrainingCollectionPage extends ConsumerStatefulWidget {
  const TrainingCollectionPage({
    required this.collectionId,
    this.selectedSection = 'primary',
    super.key,
  });

  final String collectionId;
  final String selectedSection;

  @override
  ConsumerState<TrainingCollectionPage> createState() =>
      _TrainingCollectionPageState();
}

class _TrainingCollectionPageState
    extends ConsumerState<TrainingCollectionPage> {
  late String _section = _validSection(widget.selectedSection);

  bool get _isTeacher => widget.collectionId == 'teacher';

  String get _title =>
      _isTeacher ? 'Teacher Training Videos' : 'Student Teaching Videos';

  String get _basePath =>
      _isTeacher ? '/training/teacher-videos' : '/training/student-videos';

  String _validSection(String section) =>
      trainingSections.any((item) => item.$1 == section) ? section : 'primary';

  @override
  void didUpdateWidget(covariant TrainingCollectionPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.collectionId != widget.collectionId ||
        oldWidget.selectedSection != widget.selectedSection) {
      _section = _validSection(widget.selectedSection);
    }
  }

  @override
  Widget build(BuildContext context) {
    watchLocale(context);
    final request = TrainingCollectionContext(
      collection: widget.collectionId,
      section: _section,
    );
    final state = ref.watch(trainingCoursesProvider(request));
    return TrainingScaffold(
      title: _title,
      backPath: '/more',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SectionSelector(
            selectedSection: _section,
            onSelected: (section) {
              if (section != _section) {
                setState(() => _section = section);
              }
            },
          ),
          Expanded(
            child: state.when(
              loading: () => const PublicContentLoading(),
              error: (error, _) {
                if (error is PublicContentNotFoundFailure) {
                  return PublicContentEmpty(
                    title: tr("Courses unavailable"),
                    message: tr("This collection is unavailable."),
                  );
                }
                return PublicContentError(
                  error: error,
                  onRetry: () =>
                      ref.invalidate(trainingCoursesProvider(request)),
                );
              },
              data: (page) => page.items.isEmpty
                  ? PublicContentEmpty(
                      title: tr("No courses yet"),
                      message: tr("There are no courses in this category."),
                    )
                  : ListView.separated(
                      key: const ValueKey('training-course-list'),
                      padding: const EdgeInsets.all(DsfSpacing.md),
                      itemCount: page.items.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: DsfSpacing.md),
                      itemBuilder: (context, index) => _CourseCard(
                        course: page.items[index],
                        onTap: () {
                          PageLinks.open(
                            context,
                            '$_basePath/${page.items[index].id}?section=$_section',
                          );
                        },
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionSelector extends StatelessWidget {
  const _SectionSelector({
    required this.selectedSection,
    required this.onSelected,
  });

  final String selectedSection;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    watchLocale(context);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(
        DsfSpacing.md,
        DsfSpacing.md,
        DsfSpacing.md,
        DsfSpacing.sm,
      ),
      child: Row(
        children: [
          for (final section in trainingSections) ...[
            if (section != trainingSections.first)
              const SizedBox(width: DsfSpacing.sm),
            ChoiceChip(
              key: ValueKey('training-section-${section.$1}'),
              label: Text(tr(section.$2)),
              selected: selectedSection == section.$1,
              onSelected: (_) => onSelected(section.$1),
            ),
          ],
        ],
      ),
    );
  }
}

class _CourseCard extends StatelessWidget {
  const _CourseCard({required this.course, required this.onTap});

  final VideoCourse course;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    watchLocale(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: ValueKey('training-course-${course.id}'),
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: 16 / 9,
              child: course.thumbnailUrl == null
                  ? const ColoredBox(
                      color: DsfColors.background,
                      child: Center(
                        child: Icon(Icons.play_circle_outline, size: 42),
                      ),
                    )
                  : PublicContentImage(url: course.thumbnailUrl!),
            ),
            Padding(
              padding: const EdgeInsets.all(DsfSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    course.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: DsfSpacing.xs),
                  Text(
                    trFormat(
                      course.lessonCount == 1 ? '{p0} lesson' : '{p0} lessons',
                      [displayNumber(course.lessonCount)],
                    ),
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: DsfColors.mutedText),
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
