import '../entities/media_models.dart';

abstract interface class MediaRepository {
  Future<MediaPage<Publication>> publications(int page);
  Future<MediaPage<MediaGrade>> grades(int page);
  Future<MediaPage<GradeSong>> gradeSongs(int gradeId, int page);
  Future<MediaPage<DhammaSong>> dhammaSongs(int page);
}
