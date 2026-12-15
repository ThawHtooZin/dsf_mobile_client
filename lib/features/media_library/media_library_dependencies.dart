import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/api_client.dart';
import 'data/datasources/media_remote_data_source.dart';
import 'data/repositories/media_repository_impl.dart';
import 'domain/repositories/media_repository.dart';

final mediaRemoteDataSourceProvider = Provider<MediaRemoteDataSource>((ref) {
  return MediaRemoteDataSource(
    ref.watch(apiClientProvider),
    ref.watch(apiConfigProvider).apiBaseUrl,
  );
});

final mediaRepositoryProvider = Provider<MediaRepository>((ref) {
  return MediaRepositoryImpl(ref.watch(mediaRemoteDataSourceProvider));
});
