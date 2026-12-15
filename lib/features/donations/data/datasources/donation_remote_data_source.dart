import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';

import '../../../../core/network/csrf_token_manager.dart';
import '../../domain/entities/donation_models.dart';

class DonationRemoteDataSource {
  const DonationRemoteDataSource(this.dio, this.jar);
  final Dio dio;
  final CookieJar jar;

  Future<List<DonationMethod>> methods() async {
    final result = <DonationMethod>[];
    var page = 1;
    var last = 1;
    do {
      final response = await dio.get<Map<String, dynamic>>(
        '/api/payment-methods',
        queryParameters: {'page': page},
      );
      final body = response.data!;
      result.addAll(
        (body['data'] as List).map(
          (v) => DonationMethod.fromJson(Map<String, dynamic>.from(v as Map)),
        ),
      );
      final meta = body['meta'];
      last = meta is Map ? (meta['last_page'] as int? ?? page) : page;
      page++;
    } while (page <= last);
    return result;
  }

  Future<DonationReceipt> submit(DonationDraft draft) async {
    final token = await CsrfTokenManager(
      dio: dio,
      cookieJar: jar,
    ).prepareStateChangingRequest();
    final form = FormData();
    form.fields.addAll([
      MapEntry('donor_name', draft.name.trim()),
      MapEntry('email', draft.email.trim()),
      if (draft.phone.trim().isNotEmpty) MapEntry('phone', draft.phone.trim()),
      MapEntry('amount', draft.amount.trim()),
      MapEntry('payment_method_id', draft.methodId.toString()),
      if (draft.message.trim().isNotEmpty)
        MapEntry('message', draft.message.trim()),
      MapEntry('language', draft.language),
    ]);
    form.files.add(
      MapEntry(
        'payment_slip',
        MultipartFile.fromBytes(draft.slipBytes!, filename: draft.slipName),
      ),
    );
    final response = await dio.post<Map<String, dynamic>>(
      '/api/donations',
      data: form,
      options: Options(
        headers: {'X-XSRF-TOKEN': token, 'Idempotency-Key': draft.key},
      ),
    );
    final data = response.data!['data'] as Map<String, dynamic>;
    return DonationReceipt(
      data['id'] as int,
      data['status'] as String,
      DateTime.parse(data['submitted_at'] as String),
    );
  }
}
