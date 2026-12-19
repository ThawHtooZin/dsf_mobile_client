import 'package:dhamma_school_foundation/core/navigation/page_links.dart';
import 'package:dhamma_school_foundation/core/localization/translations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/dsf_theme.dart';
import '../../domain/entities/training_models.dart';
import '../../domain/failures/public_content_failure.dart';
import '../providers/public_content_providers.dart';
import '../widgets/public_content_state_widgets.dart';
import '../widgets/training_scaffold.dart';

class TrainingCoursePage extends ConsumerWidget {
  const TrainingCoursePage({
    required this.collectionId,
    required this.courseId,
    this.section = 'primary',
    super.key,
  });

  final String collectionId;
  final int courseId;
  final String section;

  String get _collectionPath => collectionId == 'teacher'
      ? '/training/teacher-videos'
      : '/training/student-videos';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    watchLocale(context);
    final key = (id: courseId, collection: collectionId);
    final state = ref.watch(trainingCourseProvider(key));
    return TrainingScaffold(
      title: state.asData?.value.title ?? tr("Course"),
      backPath: '$_collectionPath?section=$section',
      body: state.when(
        loading: () => const PublicContentLoading(),
        error: (error, _) {
          if (error is PublicContentNotFoundFailure) {
            return PublicContentEmpty(
              title: tr("Course not found"),
              message: tr("This course is unavailable."),
            );
          }
          return PublicContentError(
            error: error,
            onRetry: () => ref.invalidate(trainingCourseProvider(key)),
          );
        },
        data: (course) => _CourseContent(
          course: course,
          onLessonSelected: (lesson) {
            PageLinks.open(
              context,
              '$_collectionPath/$courseId/lessons/${lesson.id}?section=$section',
            );
          },
        ),
      ),
    );
  }
}

class _CourseContent extends StatelessWidget {
  const _CourseContent({required this.course, required this.onLessonSelected});

  final VideoCourse course;
  final ValueChanged<VideoLesson> onLessonSelected;

  @override
  Widget build(BuildContext context) {
    watchLocale(context);
    if (course.lessons.isEmpty) {
      return PublicContentEmpty(
        title: tr("No lessons yet"),
        message: tr("This course has no published lessons."),
      );
    }

    return ListView(
      key: ValueKey('training-course-detail-${course.id}'),
      padding: const EdgeInsets.all(DsfSpacing.md),
      children: [
        Text(
          course.title,
          style: Theme.of(
            context,
          ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
        ),
        if (course.description case final description?
            when description.isNotEmpty) ...[
          const SizedBox(height: DsfSpacing.sm),
          Text(description, style: const TextStyle(color: DsfColors.mutedText)),
        ],
        const SizedBox(height: DsfSpacing.lg),
        for (var index = 0; index < course.lessons.length; index++) ...[
          if (index > 0) const SizedBox(height: DsfSpacing.sm),
          _LessonRow(
            lesson: course.lessons[index],
            onTap: () => onLessonSelected(course.lessons[index]),
          ),
        ],
      ],
    );
  }
}

class _LessonRow extends StatelessWidget {
  const _LessonRow({required this.lesson, required this.onTap});

  final VideoLesson lesson;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    watchLocale(context);
    return Card(
      child: InkWell(
        key: ValueKey('training-lesson-${lesson.id}'),
        borderRadius: BorderRadius.circular(DsfRadii.card),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 64),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: DsfSpacing.md,
              vertical: DsfSpacing.sm,
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 17,
                  backgroundColor: const Color(0xFFEAF2EE),
                  child: Text(
                    '${lesson.lessonNumber}',
                    style: const TextStyle(
                      color: DsfColors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: DsfSpacing.md),
                Expanded(
                  child: Text(
                    lesson.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                const Icon(Icons.play_arrow, color: DsfColors.primary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
