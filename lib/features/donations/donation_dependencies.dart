import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/api_client.dart';
import 'data/datasources/donation_remote_data_source.dart';
import 'data/repositories/donation_repository_impl.dart';
import 'domain/repositories/donation_repository.dart';

final donationRepositoryProvider = Provider<DonationRepository>(
  (ref) => DonationRepositoryImpl(
    DonationRemoteDataSource(
      ref.watch(apiClientProvider),
      ref.watch(sessionCookieJarProvider),
    ),
  ),
);
