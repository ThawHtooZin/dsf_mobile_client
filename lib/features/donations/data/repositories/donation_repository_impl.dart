import 'package:dio/dio.dart';

import '../../../../core/network/csrf_token_manager.dart';
import '../../domain/entities/donation_models.dart';
import '../../domain/repositories/donation_repository.dart';
import '../datasources/donation_remote_data_source.dart';

class DonationRepositoryImpl implements DonationRepository {
  const DonationRepositoryImpl(this.remote);
  final DonationRemoteDataSource remote;

  Future<T> _run<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on CsrfTokenException {
      throw const DonationFailure(419);
    } on DioException catch (e) {
      final body = e.response?.data;
      final fields = <String, String>{};
      if (body is Map && body['errors'] is Map) {
        for (final entry in (body['errors'] as Map).entries) {
          final messages = entry.value;
          fields[entry.key.toString()] = messages is List && messages.isNotEmpty
              ? messages.first.toString()
              : 'Invalid value';
        }
      }
      final seconds = int.tryParse(
        e.response?.headers.value('retry-after') ?? '',
      );
      throw DonationFailure(
        e.response?.statusCode,
        fields: fields,
        unavailable:
            e.response?.statusCode == 503 &&
            body is Map &&
            body.containsKey('message'),
        retryAfter: seconds != null && seconds >= 0
            ? Duration(seconds: seconds)
            : null,
      );
    }
  }

  @override
  Future<List<DonationMethod>> methods() => _run(remote.methods);
  @override
  Future<DonationReceipt> submit(DonationDraft draft) =>
      _run(() => remote.submit(draft));
}
