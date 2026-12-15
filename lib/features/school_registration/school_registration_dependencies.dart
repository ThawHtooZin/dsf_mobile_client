import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/api_client.dart';
import 'data/datasources/school_registration_remote_data_source.dart';
import 'data/repositories/school_registration_repository_impl.dart';
import 'domain/repositories/school_registration_repository.dart';

final schoolRegistrationRepositoryProvider =
    Provider<SchoolRegistrationRepository>((ref) {
      return SchoolRegistrationRepositoryImpl(
        SchoolRegistrationRemoteDataSource(
          ref.watch(apiClientProvider),
          ref.watch(sessionCookieJarProvider),
        ),
      );
    });
