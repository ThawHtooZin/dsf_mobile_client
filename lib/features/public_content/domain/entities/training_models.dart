import 'package:flutter/foundation.dart';

class TrainingCollectionContext {
  const TrainingCollectionContext({
    required this.collection,
    required this.section,
    this.page = 1,
    this.perPage = 50,
  });

  final String collection;
  final String section;
  final int page;
  final int perPage;

  @override
  bool operator ==(Object other) =>
      other is TrainingCollectionContext &&
      other.collection == collection &&
      other.section == section &&
      other.page == page &&
      other.perPage == perPage;

  @override
  int get hashCode => Object.hash(collection, section, page, perPage);
}

class VideoCourse {
  const VideoCourse({
    required this.id,
    required this.collection,
    required this.section,
    required this.sectionLabel,
    required this.title,
    required this.description,
    required this.thumbnailUrl,
    required this.lessonCount,
    required this.sortOrder,
    required this.lessons,
  });

  final int id;
  final String collection;
  final String section;
  final String sectionLabel;
  final String title;
  final String? description;
  final String? thumbnailUrl;
  final int lessonCount;
  final int sortOrder;
  final List<VideoLesson> lessons;

  factory VideoCourse.fromJson(Map<String, dynamic> json) {
    final lessonData = json['lessons'];
    final lessons = lessonData is List
        ? lessonData
              .map((item) => VideoLesson.fromJson(_trainingMap(item)))
              .toList()
        : <VideoLesson>[];
    lessons.sort(_compareLessons);
    return VideoCourse(
      id: _trainingInt(json['id'], 'course.id'),
      collection: _trainingString(json['collection'], 'course.collection'),
      section: _trainingString(json['section'], 'course.section'),
      sectionLabel: _trainingString(
        json['section_label'],
        'course.section_label',
      ),
      title: _trainingString(json['title'], 'course.title'),
      description: _trainingNullableString(json['description']),
      thumbnailUrl: _trainingNullableString(json['thumbnail_url']),
      lessonCount: _trainingInt(json['lesson_count'], 'course.lesson_count'),
      sortOrder: _trainingInt(json['sort_order'], 'course.sort_order'),
      lessons: List.unmodifiable(lessons),
    );
  }
}

class VideoLesson {
  const VideoLesson({
    required this.id,
    required this.lessonNumber,
    required this.title,
    required this.description,
    required this.mediaType,
    required this.youtubeEmbedUrl,
    required this.durationSeconds,
    required this.sortOrder,
    required this.course,
    required this.previousLesson,
    required this.nextLesson,
    required this.position,
    required this.totalLessons,
  });

  final int id;
  final int lessonNumber;
  final String title;
  final String? description;
  final String mediaType;
  final String? youtubeEmbedUrl;
  final int? durationSeconds;
  final int sortOrder;
  final VideoCourseContext? course;
  final VideoLessonReference? previousLesson;
  final VideoLessonReference? nextLesson;
  final int? position;
  final int? totalLessons;

  factory VideoLesson.fromJson(Map<String, dynamic> json) {
    final course = json['grade'];
    final previous = json['previous_lesson'];
    final next = json['next_lesson'];
    final id = _trainingInt(json['id'], 'lesson.id');
    final lessonNumber = _trainingInt(
      json['lesson_number'],
      'lesson.lesson_number',
    );
    return VideoLesson(
      id: id,
      lessonNumber: lessonNumber,
      title: _trainingString(json['title'], 'lesson.title'),
      description: _trainingNullableString(json['description']),
      mediaType: _trainingNullableString(json['media_type']) ?? '',
      youtubeEmbedUrl: _trainingNullableString(json['youtube_embed_url']),
      durationSeconds: _trainingNullableInt(json['duration_seconds']),
      sortOrder:
          _trainingNullableInt(json['sort_order']) ??
          (lessonNumber > 0 ? lessonNumber : id),
      course: course is Map
          ? VideoCourseContext.fromJson(_trainingMap(course))
          : null,
      previousLesson: previous is Map
          ? VideoLessonReference.fromJson(_trainingMap(previous))
          : null,
      nextLesson: next is Map
          ? VideoLessonReference.fromJson(_trainingMap(next))
          : null,
      position: _trainingNullableInt(json['position']),
      totalLessons: _trainingNullableInt(json['total_lessons']),
    );
  }
}

int _compareLessons(VideoLesson left, VideoLesson right) {
  final order = left.sortOrder.compareTo(right.sortOrder);
  if (order != 0) return order;
  final number = left.lessonNumber.compareTo(right.lessonNumber);
  if (number != 0) return number;
  return left.id.compareTo(right.id);
}

class VideoCourseContext {
  const VideoCourseContext({
    required this.id,
    required this.title,
    required this.section,
    required this.sectionLabel,
  });

  final int id;
  final String title;
  final String section;
  final String sectionLabel;

  factory VideoCourseContext.fromJson(Map<String, dynamic> json) {
    return VideoCourseContext(
      id: _trainingInt(json['id'], 'lesson.grade.id'),
      title: _trainingString(json['title'], 'lesson.grade.title'),
      section: _trainingString(json['section'], 'lesson.grade.section'),
      sectionLabel: _trainingString(
        json['section_label'],
        'lesson.grade.section_label',
      ),
    );
  }
}

class VideoLessonReference {
  const VideoLessonReference({required this.id, required this.title});

  final int id;
  final String title;

  factory VideoLessonReference.fromJson(Map<String, dynamic> json) {
    return VideoLessonReference(
      id: _trainingInt(json['id'], 'lesson_reference.id'),
      title: _trainingString(json['title'], 'lesson_reference.title'),
    );
  }
}

Map<String, dynamic> _trainingMap(Object? value) {
  if (value is Map) return value.cast<String, dynamic>();
  throw const FormatException('Invalid training response object.');
}

int _trainingInt(Object? value, String field) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) {
    final parsed = int.tryParse(value.trim());
    if (parsed != null) return parsed;
  }
  if (kDebugMode) {
    debugPrint('Training API field $field was ${value.runtimeType}; using 0.');
  }
  return 0;
}

int? _trainingNullableInt(Object? value) {
  if (value == null) return null;
  if (value is String && value.trim().isEmpty) return null;
  return _trainingInt(value, 'optional number');
}

String _trainingString(Object? value, String field) {
  if (value is String) return value;
  throw FormatException(
    'Invalid training text: $field (${value.runtimeType}).',
  );
}

String? _trainingNullableString(Object? value) =>
    value is String && value.isNotEmpty ? value : null;
