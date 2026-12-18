import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/public_content_models.dart';
import '../../domain/entities/training_models.dart';
import '../../../../core/network/loading_deadline.dart';
import '../../public_content_dependencies.dart';

final announcementPreviewProvider = FutureProvider<List<Announcement>>((
  ref,
) async {
  final page = await withLoadingDeadlineFor(
    ref,
    () => ref
        .watch(publicContentRepositoryProvider)
        .getAnnouncements(page: 1, perPage: 50),
  );
  return page.items.take(3).toList(growable: false);
}, retry: noLoadingRetry);

final activityPreviewProvider = FutureProvider<List<Activity>>((ref) async {
  final page = await withLoadingDeadlineFor(
    ref,
    () => ref
        .watch(publicContentRepositoryProvider)
        .getActivities(page: 1, perPage: 50),
  );
  return page.items.take(3).toList(growable: false);
}, retry: noLoadingRetry);

final announcementsPageProvider =
    FutureProvider.family<PublicContentPage<Announcement>, int>((ref, page) {
      return withLoadingDeadlineFor(
        ref,
        () => ref
            .watch(publicContentRepositoryProvider)
            .getAnnouncements(page: page, perPage: 15),
      );
    }, retry: noLoadingRetry);

final announcementProvider = FutureProvider.family<Announcement, int>((
  ref,
  id,
) {
  return withLoadingDeadlineFor(
    ref,
    () => ref.watch(publicContentRepositoryProvider).getAnnouncement(id),
  );
}, retry: noLoadingRetry);

final activitiesPageProvider =
    FutureProvider.family<PublicContentPage<Activity>, int>((ref, page) {
      return withLoadingDeadlineFor(
        ref,
        () => ref
            .watch(publicContentRepositoryProvider)
            .getActivities(page: page, perPage: 15),
      );
    }, retry: noLoadingRetry);

final activityProvider = FutureProvider.family<Activity, int>((ref, id) {
  return withLoadingDeadlineFor(
    ref,
    () => ref.watch(publicContentRepositoryProvider).getActivity(id),
  );
}, retry: noLoadingRetry);

final trainingCoursesProvider =
    FutureProvider.family<
      PublicContentPage<VideoCourse>,
      TrainingCollectionContext
    >((ref, context) {
      return withLoadingDeadlineFor(
        ref,
        () => ref
            .watch(publicContentRepositoryProvider)
            .getTrainingCourses(context: context),
      );
    }, retry: noLoadingRetry);

final trainingCourseProvider =
    FutureProvider.family<VideoCourse, ({int id, String collection})>((
      ref,
      key,
    ) {
      return withLoadingDeadlineFor(
        ref,
        () => ref
            .watch(publicContentRepositoryProvider)
            .getTrainingCourse(id: key.id, collection: key.collection),
      );
    }, retry: noLoadingRetry);

final trainingLessonsProvider =
    FutureProvider.family<
      PublicContentPage<VideoLesson>,
      ({int courseId, String collection})
    >((ref, key) {
      return withLoadingDeadlineFor(
        ref,
        () => ref
            .watch(publicContentRepositoryProvider)
            .getTrainingLessons(
              courseId: key.courseId,
              collection: key.collection,
            ),
      );
    }, retry: noLoadingRetry);

final trainingLessonProvider =
    FutureProvider.family<VideoLesson, ({int id, String collection})>((
      ref,
      key,
    ) {
      return withLoadingDeadlineFor(
        ref,
        () => ref
            .watch(publicContentRepositoryProvider)
            .getTrainingLesson(id: key.id, collection: key.collection),
      );
    }, retry: noLoadingRetry);
