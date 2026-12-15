import 'package:dio/dio.dart';

import '../../../../core/network/csrf_token_manager.dart';

import '../../domain/entities/school_registration_draft.dart';
import '../../domain/repositories/school_registration_repository.dart';
import '../datasources/school_registration_remote_data_source.dart';

class SchoolRegistrationRepositoryImpl implements SchoolRegistrationRepository {
  const SchoolRegistrationRepositoryImpl(this.remote);
  final SchoolRegistrationRemoteDataSource remote;
  @override
  Future<RegistrationReceipt> submit(SchoolRegistrationDraft draft) async {
    try {
      return await remote.submit(draft);
    } on CsrfTokenException {
      throw const RegistrationFailure(419, {});
    } on DioException catch (error) {
      final body = error.response?.data;
      final errors = <String, String>{};
      if (body is Map && body['errors'] is Map) {
        for (final entry in (body['errors'] as Map).entries) {
          errors[entry.key.toString()] = 'ဤအချက်အလက်ကို စစ်ဆေးပါ။';
        }
      }
      final seconds = int.tryParse(
        error.response?.headers.value('retry-after') ?? '',
      );
      throw RegistrationFailure(
        error.response?.statusCode,
        errors,
        retryAfter: seconds != null && seconds >= 0
            ? Duration(seconds: seconds)
            : null,
      );
    }
  }
}
