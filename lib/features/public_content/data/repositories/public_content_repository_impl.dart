import '../../domain/entities/public_content_models.dart';
import '../../domain/entities/training_models.dart';
import '../../domain/repositories/public_content_repository.dart';
import '../datasources/public_content_remote_data_source.dart';

class PublicContentRepositoryImpl implements PublicContentRepository {
  const PublicContentRepositoryImpl(this._remoteDataSource);

  final PublicContentRemoteDataSource _remoteDataSource;

  @override
  Future<PublicContentPage<Announcement>> getAnnouncements({
    required int page,
    int perPage = 15,
  }) => _remoteDataSource.getAnnouncements(page: page, perPage: perPage);

  @override
  Future<Announcement> getAnnouncement(int id) =>
      _remoteDataSource.getAnnouncement(id);

  @override
  Future<PublicContentPage<Activity>> getActivities({
    required int page,
    int perPage = 15,
  }) => _remoteDataSource.getActivities(page: page, perPage: perPage);

  @override
  Future<Activity> getActivity(int id) => _remoteDataSource.getActivity(id);

  @override
  Future<PublicContentPage<VideoCourse>> getTrainingCourses({
    required TrainingCollectionContext context,
  }) => _remoteDataSource.getTrainingCourses(context: context);

  @override
  Future<VideoCourse> getTrainingCourse({
    required int id,
    required String collection,
  }) => _remoteDataSource.getTrainingCourse(id: id, collection: collection);

  @override
  Future<PublicContentPage<VideoLesson>> getTrainingLessons({
    required int courseId,
    required String collection,
    int page = 1,
    int perPage = 50,
  }) => _remoteDataSource.getTrainingLessons(
    courseId: courseId,
    collection: collection,
    page: page,
    perPage: perPage,
  );

  @override
  Future<VideoLesson> getTrainingLesson({
    required int id,
    required String collection,
  }) => _remoteDataSource.getTrainingLesson(id: id, collection: collection);
}
