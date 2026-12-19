import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dhamma_school_foundation/features/donations/data/datasources/donation_remote_data_source.dart';
import 'package:dhamma_school_foundation/features/donations/domain/entities/donation_models.dart';

void main() {
  test('submits multipart with CSRF and idempotency headers', () async {
    final jar = CookieJar();
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
    final draft = DonationDraft(
      name: 'Donor',
      email: 'd@example.com',
      amount: '10',
      methodId: 1,
      slipBytes: [1, 2],
      slipName: 'slip.png',
      language: 'en',
    );
    final paths = <String>[];
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          paths.add(options.path);
          if (options.path == '/sanctum/csrf-cookie') {
            await jar.saveFromResponse(Uri.parse('https://example.test'), [
              Cookie('XSRF-TOKEN', 'token'),
            ]);
            handler.resolve(Response(requestOptions: options, statusCode: 204));
            return;
          }
          expect(options.headers['X-XSRF-TOKEN'], 'token');
          expect(options.headers['Idempotency-Key'], draft.key);
          final form = options.data as FormData;
          expect(
            Map<String, String>.fromEntries(form.fields)['payment_method_id'],
            '1',
          );
          expect(form.files.single.key, 'payment_slip');
          handler.resolve(
            Response(
              requestOptions: options,
              statusCode: 201,
              data: {
                'data': {
                  'id': 1,
                  'status': 'pending',
                  'submitted_at': '2026-12-15T00:00:00Z',
                },
              },
            ),
          );
        },
      ),
    );
    final receipt = await DonationRemoteDataSource(dio, jar).submit(draft);
    expect(receipt.status, 'pending');
    expect(paths, ['/sanctum/csrf-cookie', '/api/donations']);
    dio.close();
  });
}
