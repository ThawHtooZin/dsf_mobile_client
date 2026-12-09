import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import 'data/datasources/public_content_remote_data_source.dart';
import 'data/repositories/public_content_repository_impl.dart';
import 'domain/repositories/public_content_repository.dart';

final publicContentRemoteDataSourceProvider =
    Provider<PublicContentRemoteDataSource>((ref) {
      return PublicContentRemoteDataSource(ref.watch(apiClientProvider));
    });

final publicContentRepositoryProvider = Provider<PublicContentRepository>((
  ref,
) {
  return PublicContentRepositoryImpl(
    ref.watch(publicContentRemoteDataSourceProvider),
  );
});
