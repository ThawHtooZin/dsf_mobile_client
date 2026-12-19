import 'dart:async';
import 'dart:typed_data';

import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:dhamma_school_foundation/core/network/api_client.dart';
import 'package:dhamma_school_foundation/core/network/api_config.dart';
import 'package:dhamma_school_foundation/core/network/loading_deadline.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'a stalled load times out and cancels its requests at 10 seconds',
    (tester) async {
      final pending = Completer<int>();
      CancelToken? captured;
      final load = withLoadingDeadline(() {
        final token = currentLoadingToken!;
        captured = token;
        expect(token.isCancelled, isFalse);
        return pending.future;
      });
      Object? failure;
      load.catchError((Object error) {
        failure = error;
        return 0;
      });
      await tester.pump(const Duration(seconds: 9));
      await tester.pump(const Duration(seconds: 1));
      expect(failure, isA<TimeoutException>());
      expect(captured!.isCancelled, isTrue);
      expect(currentLoadingToken, isNull);
    },
  );

  testWidgets('nested loads share the original deadline and cancellation', (
    tester,
  ) async {
    CancelToken? innerToken;
    final load = withLoadingDeadline(() async {
      final outerToken = currentLoadingToken;
      await Future<void>.delayed(const Duration(seconds: 6));
      return withLoadingDeadline(() {
        innerToken = currentLoadingToken;
        if (!identical(innerToken, outerToken)) {
          throw StateError('Nested load received a different token');
        }
        return Completer<int>().future;
      });
    });
    Object? failure;
    load.catchError((Object error) {
      failure = error;
      return 0;
    });
    await tester.pump(const Duration(seconds: 6));
    await tester.pump(const Duration(seconds: 4));
    expect(failure, isA<TimeoutException>());
    expect(innerToken!.isCancelled, isTrue);
  });

  test('disposing a provider cancels its pending load', () async {
    CancelToken? token;
    late Future<int> load;
    final provider = Provider<int>((ref) {
      load = withLoadingDeadlineFor(ref, () {
        token = currentLoadingToken;
        return Completer<int>().future;
      });
      return 1;
    });
    final container = ProviderContainer();
    container.read(provider);
    final failure = expectLater(load, throwsA(anything));
    container.dispose();
    await failure;
    expect(token!.isCancelled, isTrue);
  });

  testWidgets('the API client receives the deadline cancellation token', (
    tester,
  ) async {
    final container = ProviderContainer(
      overrides: [
        apiConfigProvider.overrideWithValue(
          ApiConfig.fromValues(
            apiBaseUrl: 'https://example.test',
            authOrigin: 'https://example.test',
          ),
        ),
        sessionCookieJarProvider.overrideWithValue(CookieJar()),
      ],
    );
    addTearDown(container.dispose);
    final adapter = _StalledAdapter();
    final client = container.read(apiClientProvider)
      ..httpClientAdapter = adapter;
    Object? failure;
    final load = withLoadingDeadline(() => client.get<Object?>('/api/test'));
    load.catchError((Object error) {
      failure = error;
      return Response<Object?>(requestOptions: RequestOptions(path: '/'));
    });
    for (var i = 0; i < 5 && adapter.request == null; i++) {
      await tester.pump(const Duration(milliseconds: 1));
    }
    expect(adapter.request, isNotNull, reason: 'Request error: $failure');
    expect(adapter.request!.cancelToken, isNotNull);
    await tester.pump(loadingDeadline);
    expect(failure, isA<TimeoutException>());
    expect(adapter.request!.cancelToken!.isCancelled, isTrue);
  });
}

class _StalledAdapter implements HttpClientAdapter {
  RequestOptions? request;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    request = options;
    return Completer<ResponseBody>().future;
  }

  @override
  void close({bool force = false}) {}
}
