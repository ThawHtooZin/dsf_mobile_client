import '../entities/public_content_models.dart';
import '../entities/training_models.dart';

abstract interface class PublicContentRepository {
  Future<PublicContentPage<Announcement>> getAnnouncements({
    required int page,
    int perPage = 15,
  });

  Future<Announcement> getAnnouncement(int id);

  Future<PublicContentPage<Activity>> getActivities({
    required int page,
    int perPage = 15,
  });

  Future<Activity> getActivity(int id);

  Future<PublicContentPage<VideoCourse>> getTrainingCourses({
    required TrainingCollectionContext context,
  });

  Future<VideoCourse> getTrainingCourse({
    required int id,
    required String collection,
  });

  Future<PublicContentPage<VideoLesson>> getTrainingLessons({
    required int courseId,
    required String collection,
    int page = 1,
    int perPage = 50,
  });

  Future<VideoLesson> getTrainingLesson({
    required int id,
    required String collection,
  });
}
