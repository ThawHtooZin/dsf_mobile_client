import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/public_content_models.dart';
import '../../domain/entities/training_models.dart';
import '../../public_content_dependencies.dart';

final announcementPreviewProvider = FutureProvider<List<Announcement>>((
  ref,
) async {
  final page = await ref
      .watch(publicContentRepositoryProvider)
      .getAnnouncements(page: 1, perPage: 50);
  return page.items.take(3).toList(growable: false);
});

final activityPreviewProvider = FutureProvider<List<Activity>>((ref) async {
  final page = await ref
      .watch(publicContentRepositoryProvider)
      .getActivities(page: 1, perPage: 50);
  return page.items.take(3).toList(growable: false);
});

final announcementsPageProvider =
    FutureProvider.family<PublicContentPage<Announcement>, int>((ref, page) {
      return ref
          .watch(publicContentRepositoryProvider)
          .getAnnouncements(page: page, perPage: 15);
    });

final announcementProvider = FutureProvider.family<Announcement, int>((
  ref,
  id,
) {
  return ref.watch(publicContentRepositoryProvider).getAnnouncement(id);
});

final activitiesPageProvider =
    FutureProvider.family<PublicContentPage<Activity>, int>((ref, page) {
      return ref
          .watch(publicContentRepositoryProvider)
          .getActivities(page: page, perPage: 15);
    });

final activityProvider = FutureProvider.family<Activity, int>((ref, id) {
  return ref.watch(publicContentRepositoryProvider).getActivity(id);
});

final trainingCoursesProvider =
    FutureProvider.family<
      PublicContentPage<VideoCourse>,
      TrainingCollectionContext
    >((ref, context) {
      return ref
          .watch(publicContentRepositoryProvider)
          .getTrainingCourses(context: context);
    });

final trainingCourseProvider =
    FutureProvider.family<VideoCourse, ({int id, String collection})>((
      ref,
      key,
    ) {
      return ref
          .watch(publicContentRepositoryProvider)
          .getTrainingCourse(id: key.id, collection: key.collection);
    });

final trainingLessonsProvider =
    FutureProvider.family<
      PublicContentPage<VideoLesson>,
      ({int courseId, String collection})
    >((ref, key) {
      return ref
          .watch(publicContentRepositoryProvider)
          .getTrainingLessons(
            courseId: key.courseId,
            collection: key.collection,
          );
    });

final trainingLessonProvider =
    FutureProvider.family<VideoLesson, ({int id, String collection})>((
      ref,
      key,
    ) {
      return ref
          .watch(publicContentRepositoryProvider)
          .getTrainingLesson(id: key.id, collection: key.collection);
    });
