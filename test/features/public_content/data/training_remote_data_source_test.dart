import 'package:dio/dio.dart';
import 'package:dhamma_school_foundation/features/public_content/data/datasources/public_content_remote_data_source.dart';
import 'package:dhamma_school_foundation/features/public_content/domain/entities/training_models.dart';
import 'package:dhamma_school_foundation/features/public_content/domain/failures/public_content_failure.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('course listing sends collection and section filters', () async {
    final requests = <RequestOptions>[];
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          requests.add(options);
          handler.resolve(
            Response(
              requestOptions: options,
              data: {
                'data': [
                  _course(id: 7, collection: 'teacher', section: 'middle'),
                ],
                'meta': {
                  'current_page': 1,
                  'last_page': 1,
                  'per_page': 50,
                  'total': 1,
                },
              },
            ),
          );
        },
      ),
    );

    final page = await PublicContentRemoteDataSource(dio).getTrainingCourses(
      context: const TrainingCollectionContext(
        collection: 'teacher',
        section: 'middle',
      ),
    );

    expect(requests.single.uri.path, '/api/tot/grades');
    expect(requests.single.queryParameters, {
      'collection': 'teacher',
      'section': 'middle',
      'page': 1,
      'per_page': 50,
    });
    expect(page.items.single.collection, 'teacher');
    expect(page.items.single.section, 'middle');
    expect(page.items.single.lessonCount, 2);
    expect(page.total, 1);
  });

  test('course detail maps ordered lessons and optional fields', () async {
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          handler.resolve(
            Response(
              requestOptions: options,
              data: {
                'data': _course(
                  id: 8,
                  lessons: [
                    _lesson(id: 21, number: 1),
                    _lesson(id: 22, number: 2),
                  ],
                ),
              },
            ),
          );
        },
      ),
    );

    final course = await PublicContentRemoteDataSource(
      dio,
    ).getTrainingCourse(id: 8, collection: 'student');

    expect(course.id, 8);
    expect(course.description, isNull);
    expect(course.thumbnailUrl, isNull);
    expect(course.lessons.map((lesson) => lesson.id), [21, 22]);
  });

  test('lesson metadata tolerates missing numeric values', () {
    final payload = _lesson(id: 21, number: 1)
      ..['sort_order'] = null
      ..['duration_seconds'] = '';

    final lesson = VideoLesson.fromJson(payload);

    expect(lesson.id, 21);
    expect(lesson.sortOrder, 1);
    expect(lesson.durationSeconds, isNull);
  });

  test('orders lessons by lesson number and ID when sort order is null', () {
    final lessons = [
      _lesson(id: 22, number: 2)..['sort_order'] = null,
      _lesson(id: 21, number: 1)..['sort_order'] = null,
    ];

    final course = VideoCourse.fromJson(_course(id: 8, lessons: lessons));

    expect(course.lessons.map((lesson) => lesson.id), [21, 22]);
    expect(course.lessons.map((lesson) => lesson.sortOrder), [1, 2]);
  });

  test(
    'lesson list and lesson detail retain YouTube navigation fields',
    () async {
      final requests = <RequestOptions>[];
      final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            requests.add(options);
            final data = options.uri.path.endsWith('/lessons')
                ? {
                    'data': [_lesson(id: 21, number: 1)],
                    'meta': {'current_page': 1, 'last_page': 1, 'total': 1},
                  }
                : {
                    'data': _lesson(
                      id: 21,
                      number: 1,
                      detail: true,
                      previous: null,
                      next: {'id': 22, 'title': 'Next lesson'},
                    ),
                  };
            handler.resolve(Response(requestOptions: options, data: data));
          },
        ),
      );
      final source = PublicContentRemoteDataSource(dio);

      final list = await source.getTrainingLessons(
        courseId: 8,
        collection: 'student',
      );
      final lesson = await source.getTrainingLesson(
        id: 21,
        collection: 'student',
      );

      expect(requests.map((request) => request.uri.path), [
        '/api/tot/grades/8/lessons',
        '/api/tot/lessons/21',
      ]);
      expect(
        requests.every((request) {
          return request.queryParameters['collection'] == 'student';
        }),
        isTrue,
      );
      expect(
        list.items.single.youtubeEmbedUrl,
        'https://www.youtube.com/embed/abc123XYZ90',
      );
      expect(lesson.position, 1);
      expect(lesson.totalLessons, 2);
      expect(lesson.nextLesson?.id, 22);
      expect(lesson.course?.id, 8);
    },
  );

  test(
    'invalid response and not-found status use public content failures',
    () async {
      final invalidDio = Dio(BaseOptions(baseUrl: 'https://example.test'));
      invalidDio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) => handler.resolve(
            Response(requestOptions: options, data: {'data': null}),
          ),
        ),
      );
      await expectLater(
        PublicContentRemoteDataSource(
          invalidDio,
        ).getTrainingLesson(id: 404, collection: 'student'),
        throwsA(isA<PublicContentFailure>()),
      );

      final missingDio = Dio(BaseOptions(baseUrl: 'https://example.test'));
      missingDio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) => handler.reject(
            DioException(
              requestOptions: options,
              response: Response(requestOptions: options, statusCode: 404),
            ),
          ),
        ),
      );
      await expectLater(
        PublicContentRemoteDataSource(
          missingDio,
        ).getTrainingLesson(id: 404, collection: 'student'),
        throwsA(isA<PublicContentNotFoundFailure>()),
      );
    },
  );
}

Map<String, Object?> _course({
  required int id,
  String collection = 'student',
  String section = 'primary',
  List<Map<String, Object?>> lessons = const [],
}) => {
  'id': id,
  'collection': collection,
  'section': section,
  'section_label': section,
  'title': 'Course $id',
  'description': null,
  'thumbnail_url': null,
  'lesson_count': lessons.isEmpty ? 2 : lessons.length,
  'sort_order': 1,
  'is_published': true,
  'lessons': lessons,
};

Map<String, Object?> _lesson({
  required int id,
  required int number,
  bool detail = false,
  Map<String, Object?>? previous = const {'id': 20, 'title': 'Previous lesson'},
  Map<String, Object?>? next = const {'id': 22, 'title': 'Next lesson'},
}) => {
  'id': id,
  'lesson_number': number,
  'title': 'Lesson $number',
  'description': null,
  'media_type': 'youtube',
  'video_url': null,
  'youtube_embed_url': 'https://www.youtube.com/embed/abc123XYZ90',
  'duration_seconds': 90,
  'sort_order': number,
  'is_published': true,
  if (detail) ...{
    'grade': {
      'id': 8,
      'title': 'Course 8',
      'section': 'primary',
      'section_label': 'Primary',
    },
    'previous_lesson': previous,
    'next_lesson': next,
    'position': 1,
    'total_lessons': 2,
  },
};
