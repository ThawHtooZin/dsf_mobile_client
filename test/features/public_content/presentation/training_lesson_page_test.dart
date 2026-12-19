import 'package:dhamma_school_foundation/features/public_content/domain/failures/public_content_failure.dart';
import 'package:dhamma_school_foundation/features/public_content/domain/entities/training_models.dart';
import 'package:dhamma_school_foundation/features/public_content/presentation/pages/training_lesson_page.dart';
import 'package:dhamma_school_foundation/features/public_content/presentation/widgets/activity_youtube_media.dart';
import 'package:dhamma_school_foundation/features/public_content/presentation/widgets/training_youtube_media.dart';
import 'package:dhamma_school_foundation/features/public_content/public_content_dependencies.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../training_test_support.dart';

void main() {
  test('accepts only valid YouTube sources for lesson playback', () {
    expect(
      TrainingYouTubeMedia.validatedSource(
        'youtube',
        'https://youtu.be/abc123XYZ90',
      ),
      'https://www.youtube.com/embed/abc123XYZ90',
    );
    expect(
      TrainingYouTubeMedia.validatedSource(
        'video_upload',
        'https://media.example.test/lesson.mp4',
      ),
      isNull,
    );
    expect(
      TrainingYouTubeMedia.validatedSource(
        'youtube',
        'https://video.example.test/lesson.mp4',
      ),
      isNull,
    );
  });

  testWidgets('shows lesson position, adjacent controls, and course list', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(412, 915));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final lessons = [
      testVideoLesson(
        id: 31,
        number: 1,
        title: 'Lesson One',
        mediaType: 'video_upload',
        youtubeEmbedUrl: null,
        next: const VideoLessonReference(id: 32, title: 'Lesson Two'),
      ),
      testVideoLesson(
        id: 32,
        number: 2,
        title: 'Lesson Two',
        mediaType: 'video_upload',
        youtubeEmbedUrl: null,
        previous: const VideoLessonReference(id: 31, title: 'Lesson One'),
      ),
    ];
    final router = _router();
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          publicContentRepositoryProvider.overrideWithValue(
            FakeTrainingRepository(
              course: testVideoCourse(lessons: lessons),
              lesson: lessons.first,
            ),
          ),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 20));

    expect(find.text('Lesson One'), findsWidgets);
    expect(find.text('1 / 2'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('training-previous-lesson')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('training-next-lesson')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('training-lesson-list-32')),
      findsOneWidget,
    );
    expect(find.text('Video unavailable'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('skips non-YouTube and invalid YouTube links', (tester) async {
    final router = _router();
    addTearDown(router.dispose);
    await tester.pumpWidget(
      _lessonApp(
        router,
        testVideoLesson(mediaType: 'video_upload', youtubeEmbedUrl: null),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 20));

    expect(find.text('Video unavailable'), findsOneWidget);
    expect(find.byType(ActivityYouTubeMedia), findsNothing);
    expect(tester.takeException(), isNull);

    final invalidRouter = _router();
    addTearDown(invalidRouter.dispose);
    await tester.pumpWidget(
      _lessonApp(
        invalidRouter,
        testVideoLesson(youtubeEmbedUrl: 'https://elsewhere.example/video'),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 20));
    expect(find.text('Video unavailable'), findsOneWidget);
    expect(find.byType(ActivityYouTubeMedia), findsNothing);
  });

  testWidgets('shows retryable error and not-found states', (tester) async {
    final errorRouter = _router();
    addTearDown(errorRouter.dispose);
    await tester.pumpWidget(
      _lessonApp(errorRouter, testVideoLesson(), error: StateError('offline')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 20));
    expect(find.text('Retry'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    final missingRouter = _router();
    addTearDown(missingRouter.dispose);
    await tester.pumpWidget(
      _lessonApp(
        missingRouter,
        testVideoLesson(),
        error: const PublicContentNotFoundFailure(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 20));
    expect(find.text('Lesson not found'), findsOneWidget);
  });
}

GoRouter _router() => GoRouter(
  initialLocation: '/training/student-videos/12/lessons/31?section=middle',
  routes: [
    GoRoute(
      path: '/training/student-videos/:courseId/lessons/:lessonId',
      builder: (context, state) => TrainingLessonPage(
        collectionId: 'student',
        courseId: int.parse(state.pathParameters['courseId']!),
        lessonId: int.parse(state.pathParameters['lessonId']!),
        section: state.uri.queryParameters['section'] ?? 'primary',
      ),
    ),
  ],
);

Widget _lessonApp(GoRouter router, lesson, {Object? error}) => ProviderScope(
  overrides: [
    publicContentRepositoryProvider.overrideWithValue(
      FakeTrainingRepository(
        course: testVideoCourse(lessons: [lesson]),
        lesson: lesson,
        error: error,
      ),
    ),
  ],
  child: MaterialApp.router(routerConfig: router),
);
