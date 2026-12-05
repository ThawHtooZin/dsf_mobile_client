import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/api_client.dart';
import 'data/datasources/ecommerce_remote_data_source.dart';
import 'data/repositories/ecommerce_repository_impl.dart';
import 'domain/repositories/ecommerce_repository.dart';

final ecommerceRemoteDataSourceProvider = Provider<EcommerceRemoteDataSource>((
  ref,
) {
  return EcommerceRemoteDataSource(
    ref.watch(apiClientProvider),
    ref.watch(sessionCookieJarProvider),
  );
});

final ecommerceRepositoryProvider = Provider<EcommerceRepository>((ref) {
  return EcommerceRepositoryImpl(ref.watch(ecommerceRemoteDataSourceProvider));
});
