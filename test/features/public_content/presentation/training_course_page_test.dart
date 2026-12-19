import 'package:dhamma_school_foundation/features/public_content/presentation/pages/training_course_page.dart';
import 'package:dhamma_school_foundation/features/public_content/public_content_dependencies.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../training_test_support.dart';

void main() {
  testWidgets('shows ordered lesson rows and opens lesson route', (
    tester,
  ) async {
    final course = testVideoCourse(
      lessons: [
        testVideoLesson(id: 31, number: 1, title: 'First lesson'),
        testVideoLesson(id: 32, number: 2, title: 'Second lesson'),
      ],
    );
    final router = GoRouter(
      initialLocation: '/training/student-videos/12?section=primary',
      routes: [
        GoRoute(
          path: '/training/student-videos/:courseId',
          builder: (context, state) => TrainingCoursePage(
            collectionId: 'student',
            courseId: int.parse(state.pathParameters['courseId']!),
            section: state.uri.queryParameters['section'] ?? 'primary',
          ),
        ),
        GoRoute(
          path: '/training/student-videos/:courseId/lessons/:lessonId',
          builder: (context, state) => Scaffold(
            body: Text('Lesson ${state.pathParameters['lessonId']}'),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          publicContentRepositoryProvider.overrideWithValue(
            FakeTrainingRepository(course: course),
          ),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pump();

    await tester.pump(const Duration(milliseconds: 20));
    expect(find.text('Course One'), findsWidgets);
    expect(find.text('First lesson'), findsOneWidget);
    expect(find.text('Second lesson'), findsOneWidget);
    final lessonRow = tester.widget<InkWell>(
      find.byKey(const ValueKey('training-lesson-32')),
    );
    expect(lessonRow.onTap, isNotNull);
    lessonRow.onTap!();
    await tester.pumpAndSettle();
    expect(
      router.routerDelegate.currentConfiguration.last.matchedLocation,
      '/training/student-videos/12/lessons/32',
    );
    expect(
      (router.routerDelegate.currentConfiguration.last as ImperativeRouteMatch)
          .matches
          .uri
          .queryParameters['section'],
      'primary',
    );
  });

  testWidgets('shows concise state for a course without lessons', (
    tester,
  ) async {
    final router = GoRouter(
      initialLocation: '/training/student-videos/12',
      routes: [
        GoRoute(
          path: '/training/student-videos/:courseId',
          builder: (_, state) => TrainingCoursePage(
            collectionId: 'student',
            courseId: int.parse(state.pathParameters['courseId']!),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          publicContentRepositoryProvider.overrideWithValue(
            FakeTrainingRepository(course: testVideoCourse()),
          ),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 20));
    expect(find.text('No lessons yet'), findsOneWidget);
  });
}
