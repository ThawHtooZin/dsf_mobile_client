import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dhamma_school_foundation/features/school_registration/domain/entities/school_registration_draft.dart';
import 'package:dhamma_school_foundation/features/school_registration/data/datasources/school_registration_remote_data_source.dart';

void main() {
  test('multipart preserves ordered blank rows and local date', () async {
    final draft = SchoolRegistrationDraft.initial(now: DateTime(2026, 12, 15));
    final form = await SchoolRegistrationRemoteDataSource.buildForm(draft, [
      1,
      2,
    ]);
    expect(
      Map<String, String>.fromEntries(form.fields)['application_date'],
      '2026-12-15',
    );
    expect(
      form.fields.where((e) => e.key.endsWith('[class_name]')),
      hasLength(3),
    );
    expect(form.files.single.key, 'signature_image');
  });

  test('submits with CSRF and the stable idempotency key', () async {
    final jar = CookieJar();
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
    final draft = SchoolRegistrationDraft.initial().copyWith(
      signatureBytes: [1, 2, 3],
      signatureName: 'signature.png',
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
          } else {
            expect(options.headers['X-XSRF-TOKEN'], 'token');
            expect(options.headers['Idempotency-Key'], draft.key);
            expect(options.data, isA<FormData>());
            handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 201,
                data: {
                  'data': {'id': 7, 'submitted_at': '2026-12-15T10:00:00Z'},
                },
              ),
            );
          }
        },
      ),
    );
    final receipt = await SchoolRegistrationRemoteDataSource(
      dio,
      jar,
    ).submit(draft);
    expect(receipt.id, 7);
    expect(paths, ['/sanctum/csrf-cookie', '/api/school-registers']);
    dio.close();
  });
}
