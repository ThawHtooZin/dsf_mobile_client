import '../../domain/entities/media_models.dart';
import '../../domain/repositories/media_repository.dart';
import '../datasources/media_remote_data_source.dart';

class MediaRepositoryImpl implements MediaRepository {
  const MediaRepositoryImpl(this._remote);

  final MediaRemoteDataSource _remote;

  @override
  Future<MediaPage<Publication>> publications(int page) =>
      _remote.publications(page);

  @override
  Future<MediaPage<MediaGrade>> grades(int page) => _remote.grades(page);

  @override
  Future<MediaPage<GradeSong>> gradeSongs(int gradeId, int page) =>
      _remote.gradeSongs(gradeId, page);

  @override
  Future<MediaPage<DhammaSong>> dhammaSongs(int page) =>
      _remote.dhammaSongs(page);
}
