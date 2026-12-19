import 'package:dhamma_school_foundation/features/public_content/domain/entities/public_content_models.dart';
import 'package:dhamma_school_foundation/features/public_content/domain/entities/training_models.dart';
import 'package:dhamma_school_foundation/features/public_content/domain/repositories/public_content_repository.dart';

class FakeTrainingRepository implements PublicContentRepository {
  FakeTrainingRepository({
    this.courses = const [],
    this.course,
    this.lesson,
    this.error,
  });

  final List<VideoCourse> courses;
  final VideoCourse? course;
  final VideoLesson? lesson;
  final Object? error;

  @override
  Future<PublicContentPage<Announcement>> getAnnouncements({
    required int page,
    int perPage = 15,
  }) async => const PublicContentPage(
    items: [],
    currentPage: 1,
    lastPage: 1,
    perPage: 15,
    total: 0,
  );

  @override
  Future<Announcement> getAnnouncement(int id) => throw UnimplementedError();

  @override
  Future<PublicContentPage<Activity>> getActivities({
    required int page,
    int perPage = 15,
  }) async => const PublicContentPage(
    items: [],
    currentPage: 1,
    lastPage: 1,
    perPage: 15,
    total: 0,
  );

  @override
  Future<Activity> getActivity(int id) => throw UnimplementedError();

  @override
  Future<PublicContentPage<VideoCourse>> getTrainingCourses({
    required TrainingCollectionContext context,
  }) async {
    if (error != null) throw error!;
    return PublicContentPage(
      items: courses
          .where(
            (item) =>
                item.collection == context.collection &&
                item.section == context.section,
          )
          .toList(growable: false),
      currentPage: context.page,
      lastPage: 1,
      perPage: context.perPage,
      total: courses.length,
    );
  }

  @override
  Future<VideoCourse> getTrainingCourse({
    required int id,
    required String collection,
  }) async {
    if (error != null) throw error!;
    final match = course;
    if (match == null || match.id != id || match.collection != collection) {
      throw StateError('Course not found');
    }
    return match;
  }

  @override
  Future<PublicContentPage<VideoLesson>> getTrainingLessons({
    required int courseId,
    required String collection,
    int page = 1,
    int perPage = 50,
  }) async {
    if (error != null) throw error!;
    return PublicContentPage(
      items: course?.lessons ?? const [],
      currentPage: page,
      lastPage: 1,
      perPage: perPage,
      total: course?.lessons.length ?? 0,
    );
  }

  @override
  Future<VideoLesson> getTrainingLesson({
    required int id,
    required String collection,
  }) async {
    if (error != null) throw error!;
    VideoLesson? match = lesson?.id == id ? lesson : null;
    for (final item in course?.lessons ?? const <VideoLesson>[]) {
      if (item.id == id) match = item;
    }
    if (match == null || match.id != id) throw StateError('Lesson not found');
    return match;
  }
}

VideoCourse testVideoCourse({
  int id = 12,
  String collection = 'student',
  String section = 'primary',
  String title = 'Course One',
  String? description,
  String? thumbnailUrl,
  List<VideoLesson> lessons = const [],
}) => VideoCourse(
  id: id,
  collection: collection,
  section: section,
  sectionLabel: section,
  title: title,
  description: description,
  thumbnailUrl: thumbnailUrl,
  lessonCount: lessons.length,
  sortOrder: 1,
  lessons: lessons,
);

VideoLesson testVideoLesson({
  int id = 31,
  int number = 1,
  String title = 'Lesson One',
  String mediaType = 'youtube',
  String? youtubeEmbedUrl = 'https://www.youtube.com/embed/abc123XYZ90',
  VideoCourseContext? course = const VideoCourseContext(
    id: 12,
    title: 'Course One',
    section: 'primary',
    sectionLabel: 'Primary',
  ),
  VideoLessonReference? previous,
  VideoLessonReference? next,
  int? position = 1,
  int? totalLessons = 2,
}) => VideoLesson(
  id: id,
  lessonNumber: number,
  title: title,
  description: null,
  mediaType: mediaType,
  youtubeEmbedUrl: youtubeEmbedUrl,
  durationSeconds: null,
  sortOrder: number,
  course: course,
  previousLesson: previous,
  nextLesson: next,
  position: position,
  totalLessons: totalLessons,
);
