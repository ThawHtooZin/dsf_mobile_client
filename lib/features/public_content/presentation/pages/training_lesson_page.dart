import 'package:dhamma_school_foundation/core/localization/translations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/dsf_theme.dart';
import '../../domain/entities/training_models.dart';
import '../../domain/failures/public_content_failure.dart';
import '../providers/public_content_providers.dart';
import '../widgets/public_content_state_widgets.dart';
import '../widgets/training_scaffold.dart';
import '../widgets/training_youtube_media.dart';

class TrainingLessonPage extends ConsumerWidget {
  const TrainingLessonPage({
    required this.collectionId,
    required this.courseId,
    required this.lessonId,
    this.section = 'primary',
    super.key,
  });

  final String collectionId;
  final int courseId;
  final int lessonId;
  final String section;

  String get _collectionPath => collectionId == 'teacher'
      ? '/training/teacher-videos'
      : '/training/student-videos';

  String get _coursePath => '$_collectionPath/$courseId?section=$section';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    watchLocale(context);
    final lessonKey = (id: lessonId, collection: collectionId);
    final courseKey = (id: courseId, collection: collectionId);
    final lessonState = ref.watch(trainingLessonProvider(lessonKey));
    final courseState = ref.watch(trainingCourseProvider(courseKey));
    return TrainingScaffold(
      title: lessonState.asData?.value.title ?? tr("Lesson"),
      backPath: _coursePath,
      body: lessonState.when(
        loading: () => const PublicContentLoading(),
        error: (error, _) {
          if (error is PublicContentNotFoundFailure) {
            return PublicContentEmpty(
              title: tr("Lesson not found"),
              message: tr("This lesson is unavailable."),
            );
          }
          return PublicContentError(
            error: error,
            onRetry: () {
              ref.invalidate(trainingLessonProvider(lessonKey));
              ref.invalidate(trainingCourseProvider(courseKey));
            },
          );
        },
        data: (lesson) => _LessonContent(
          lesson: lesson,
          course: courseState.asData?.value,
          onSelectLesson: (selected) => context.replace(
            '$_collectionPath/$courseId/lessons/${selected.id}?section=$section',
          ),
        ),
      ),
    );
  }
}

class _LessonContent extends StatelessWidget {
  const _LessonContent({
    required this.lesson,
    required this.course,
    required this.onSelectLesson,
  });

  final VideoLesson lesson;
  final VideoCourse? course;
  final ValueChanged<VideoLessonReference> onSelectLesson;

  @override
  Widget build(BuildContext context) {
    watchLocale(context);
    final orderedLessons = course?.lessons ?? const <VideoLesson>[];
    return ListView(
      key: ValueKey('training-lesson-detail-${lesson.id}'),
      padding: const EdgeInsets.all(DsfSpacing.md),
      children: [
        Text(
          lesson.course?.title ?? course?.title ?? tr("Training lesson"),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: DsfColors.mutedText,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: DsfSpacing.sm),
        Text(
          lesson.title,
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
        ),
        if (lesson.position != null && lesson.totalLessons != null) ...[
          const SizedBox(height: DsfSpacing.xs),
          Text(
            '${lesson.position} / ${lesson.totalLessons}',
            style: const TextStyle(color: DsfColors.mutedText),
          ),
        ],
        const SizedBox(height: DsfSpacing.md),
        ClipRRect(
          borderRadius: BorderRadius.circular(DsfRadii.card),
          child: TrainingYouTubeMedia(
            mediaType: lesson.mediaType,
            source: lesson.youtubeEmbedUrl,
          ),
        ),
        if (lesson.description case final description?
            when description.isNotEmpty) ...[
          const SizedBox(height: DsfSpacing.md),
          Text(description),
        ],
        const SizedBox(height: DsfSpacing.md),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                key: const ValueKey('training-previous-lesson'),
                onPressed: lesson.previousLesson == null
                    ? null
                    : () => onSelectLesson(lesson.previousLesson!),
                icon: const Icon(Icons.chevron_left),
                label: Text(tr("Previous")),
              ),
            ),
            const SizedBox(width: DsfSpacing.sm),
            Expanded(
              child: FilledButton.icon(
                key: const ValueKey('training-next-lesson'),
                onPressed: lesson.nextLesson == null
                    ? null
                    : () => onSelectLesson(lesson.nextLesson!),
                icon: const Icon(Icons.chevron_right),
                label: Text(tr("Next")),
                iconAlignment: IconAlignment.end,
              ),
            ),
          ],
        ),
        if (orderedLessons.isNotEmpty) ...[
          const SizedBox(height: DsfSpacing.xl),
          Text(
            tr("Lessons"),
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: DsfSpacing.sm),
          for (final item in orderedLessons)
            ListTile(
              key: ValueKey('training-lesson-list-${item.id}'),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: DsfSpacing.sm,
              ),
              minTileHeight: 52,
              selected: item.id == lesson.id,
              selectedTileColor: const Color(0xFFEAF2EE),
              leading: CircleAvatar(
                radius: 15,
                child: Text('${item.lessonNumber}'),
              ),
              title: Text(
                item.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              onTap: item.id == lesson.id
                  ? null
                  : () => onSelectLesson(
                      VideoLessonReference(id: item.id, title: item.title),
                    ),
            ),
        ],
      ],
    );
  }
}
