import 'package:dhamma_school_foundation/core/theme/dsf_theme.dart';
import 'package:dhamma_school_foundation/features/public_content/domain/failures/public_content_failure.dart';
import 'package:dhamma_school_foundation/features/public_content/domain/repositories/public_content_repository.dart';
import 'package:dhamma_school_foundation/features/public_content/presentation/pages/training_collection_page.dart';
import 'package:dhamma_school_foundation/features/public_content/presentation/pages/training_course_page.dart';
import 'package:dhamma_school_foundation/features/public_content/public_content_dependencies.dart';
import 'package:dhamma_school_foundation/features/public_content/presentation/widgets/public_content_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../training_test_support.dart';

void main() {
  testWidgets('filters courses by category and opens a matching course', (
    tester,
  ) async {
    final repository = FakeTrainingRepository(
      courses: [
        testVideoCourse(id: 10, section: 'primary', title: 'Primary course'),
        testVideoCourse(
          id: 11,
          section: 'middle',
          title: 'Middle course',
          lessons: [testVideoLesson()],
        ),
      ],
      course: testVideoCourse(
        id: 11,
        section: 'middle',
        title: 'Middle course',
        lessons: [testVideoLesson()],
      ),
    );
    final router = _router();
    addTearDown(router.dispose);

    await tester.pumpWidget(_app(router, repository));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 20));

    expect(find.text('Middle course'), findsOneWidget);
    expect(find.text('Primary course'), findsNothing);
    expect(find.text('1 lesson'), findsOneWidget);

    final courseCard = tester.widget<InkWell>(
      find.byKey(const ValueKey('training-course-11')),
    );
    expect(courseCard.onTap, isNotNull);
    courseCard.onTap!();
    await tester.pumpAndSettle();
    expect(
      router.routerDelegate.currentConfiguration.last.matchedLocation,
      '/training/student-videos/11',
    );
    expect(
      (router.routerDelegate.currentConfiguration.last as ImperativeRouteMatch)
          .matches
          .uri
          .queryParameters['section'],
      'middle',
    );
  });

  testWidgets('category selector updates content and preserves Back', (
    tester,
  ) async {
    final repository = FakeTrainingRepository(
      courses: [testVideoCourse(id: 19, section: 'high', title: 'High course')],
    );
    final router = _router(initialSection: 'primary', startAtMore: true);
    addTearDown(router.dispose);

    await tester.pumpWidget(_app(router, repository));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open training'));
    await tester.pumpAndSettle();
    final routeBeforeSelection = router.routerDelegate.currentConfiguration;
    await tester.tap(find.byKey(const ValueKey('training-section-high')));
    await tester.pumpAndSettle();

    expect(
      router.routerDelegate.currentConfiguration,
      same(routeBeforeSelection),
    );
    expect(find.text('High course'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(
      tester.getTopLeft(find.byType(TrainingCollectionPage)).dx,
      greaterThan(0),
    );
    expect(find.text('Open training'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('Open training'), findsOneWidget);

    await tester.tap(find.text('Open training'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('training-section-middle')));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Open training'), findsOneWidget);
  });

  testWidgets('shows concise empty and retryable error states', (tester) async {
    final router = _router();
    addTearDown(router.dispose);

    await tester.pumpWidget(_app(router, FakeTrainingRepository()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 20));
    expect(find.text('No courses yet'), findsOneWidget);

    final errorRouter = _router();
    addTearDown(errorRouter.dispose);
    await tester.pumpWidget(
      _app(
        errorRouter,
        FakeTrainingRepository(error: const PublicContentFailure('Try again.')),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets('course cards use fallback when thumbnail is missing', (
    tester,
  ) async {
    final router = _router();
    addTearDown(router.dispose);
    await tester.pumpWidget(
      _app(
        router,
        FakeTrainingRepository(
          courses: [testVideoCourse(section: 'middle', thumbnailUrl: null)],
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 20));
    expect(find.byIcon(Icons.play_circle_outline), findsOneWidget);
    expect(find.byType(PublicContentImage), findsNothing);
  });
}

GoRouter _router({
  String initialSection = 'middle',
  bool startAtMore = false,
}) => GoRouter(
  initialLocation: startAtMore
      ? '/more'
      : '/training/student-videos?section=$initialSection',
  routes: [
    GoRoute(
      path: '/more',
      builder: (context, state) => Scaffold(
        body: TextButton(
          onPressed: () =>
              context.push('/training/student-videos?section=$initialSection'),
          child: const Text('Open training'),
        ),
      ),
    ),
    GoRoute(
      path: '/training/student-videos',
      builder: (context, state) => TrainingCollectionPage(
        collectionId: 'student',
        selectedSection: state.uri.queryParameters['section'] ?? 'primary',
      ),
    ),
    GoRoute(
      path: '/training/student-videos/:courseId',
      builder: (context, state) => TrainingCoursePage(
        collectionId: 'student',
        courseId: int.parse(state.pathParameters['courseId']!),
        section: state.uri.queryParameters['section'] ?? 'primary',
      ),
    ),
  ],
);

Widget _app(GoRouter router, PublicContentRepository repository) {
  return ProviderScope(
    overrides: [publicContentRepositoryProvider.overrideWithValue(repository)],
    child: MaterialApp.router(
      theme: DsfTheme.light.copyWith(platform: TargetPlatform.android),
      routerConfig: router,
    ),
  );
}
