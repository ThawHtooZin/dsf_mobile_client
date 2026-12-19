import 'package:dhamma_school_foundation/features/public_content/domain/entities/training_models.dart';
import 'package:dhamma_school_foundation/features/public_content/presentation/pages/training_lesson_page.dart';
import 'package:dhamma_school_foundation/features/public_content/public_content_dependencies.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../training_test_support.dart';

void main() {
  testWidgets('next and lesson-list selection stay in the same course', (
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
    final router = GoRouter(
      initialLocation: '/training/student-videos/12',
      routes: [
        GoRoute(
          path: '/training/student-videos/12',
          builder: (context, _) => Scaffold(
            body: TextButton(
              onPressed: () => context.push(
                '/training/student-videos/12/lessons/31?section=middle',
              ),
              child: const Text('Open lesson'),
            ),
          ),
        ),
        GoRoute(
          path: '/training/student-videos/:courseId/lessons/:lessonId',
          builder: (_, state) => TrainingLessonPage(
            collectionId: 'student',
            courseId: int.parse(state.pathParameters['courseId']!),
            lessonId: int.parse(state.pathParameters['lessonId']!),
            section: state.uri.queryParameters['section'] ?? 'primary',
          ),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          publicContentRepositoryProvider.overrideWithValue(
            FakeTrainingRepository(course: testVideoCourse(lessons: lessons)),
          ),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pump();
    await tester.tap(find.text('Open lesson'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 20));
    await tester.tap(find.byKey(const ValueKey('training-next-lesson')));
    await tester.pumpAndSettle();

    final lessonMatch =
        router.routerDelegate.currentConfiguration.last as ImperativeRouteMatch;
    expect(
      lessonMatch.matches.uri.path,
      '/training/student-videos/12/lessons/32',
    );
    expect(lessonMatch.matches.uri.queryParameters['section'], 'middle');
    expect(find.text('Lesson Two'), findsWidgets);
    expect(find.text('Video unavailable'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Open lesson'), findsOneWidget);
  });
}
