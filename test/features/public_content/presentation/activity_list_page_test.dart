import 'package:dhamma_school_foundation/features/public_content/domain/entities/public_content_models.dart';
import 'package:dhamma_school_foundation/features/public_content/domain/entities/training_models.dart';
import 'package:dhamma_school_foundation/features/public_content/domain/repositories/public_content_repository.dart';
import 'package:dhamma_school_foundation/features/public_content/public_content_dependencies.dart';
import 'package:dhamma_school_foundation/features/public_content/presentation/pages/activity_list_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows the Burmese activity label', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          publicContentRepositoryProvider.overrideWithValue(
            _EmptyPublicContentRepository(),
          ),
        ],
        child: const MaterialApp(home: ActivityListPage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('လုပ်ဆောင်ချက်များ'), findsOneWidget);
  });
}

class _EmptyPublicContentRepository implements PublicContentRepository {
  @override
  Future<VideoCourse> getTrainingCourse({
    required int id,
    required String collection,
  }) => throw UnimplementedError();

  @override
  Future<PublicContentPage<VideoCourse>> getTrainingCourses({
    required TrainingCollectionContext context,
  }) => throw UnimplementedError();

  @override
  Future<VideoLesson> getTrainingLesson({
    required int id,
    required String collection,
  }) => throw UnimplementedError();

  @override
  Future<PublicContentPage<VideoLesson>> getTrainingLessons({
    required int courseId,
    required String collection,
    int page = 1,
    int perPage = 50,
  }) => throw UnimplementedError();

  @override
  Future<PublicContentPage<Activity>> getActivities({
    required int page,
    int perPage = 15,
  }) async {
    return const PublicContentPage(
      items: [],
      currentPage: 1,
      lastPage: 1,
      perPage: 15,
      total: 0,
    );
  }

  @override
  Future<Activity> getActivity(int id) => throw UnimplementedError();

  @override
  Future<PublicContentPage<Announcement>> getAnnouncements({
    required int page,
    int perPage = 15,
  }) => throw UnimplementedError();

  @override
  Future<Announcement> getAnnouncement(int id) => throw UnimplementedError();
}
