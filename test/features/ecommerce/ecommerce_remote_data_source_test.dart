import 'dart:typed_data';

import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:dio_cookie_manager/dio_cookie_manager.dart';
import 'package:dhamma_school_foundation/features/ecommerce/data/datasources/ecommerce_remote_data_source.dart';
import 'package:dhamma_school_foundation/features/ecommerce/domain/failures/commerce_failure.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'variant cart mutations use the cart line and variant identifiers',
    () async {
      final cookieJar = CookieJar();
      final requests = <RequestOptions>[];
      final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) async {
            requests.add(options);
            if (options.path == '/sanctum/csrf-cookie') {
              await cookieJar.saveFromResponse(options.uri, [
                Cookie.fromSetCookieValue('XSRF-TOKEN=token; Path=/'),
              ]);
              handler.resolve(
                Response<void>(requestOptions: options, statusCode: 204),
              );
              return;
            }
            handler.resolve(
              Response(
                requestOptions: options,
                data: {
                  'data': {'id': 4, 'items': [], 'subtotal': 0},
                },
              ),
            );
          },
        ),
      );
      final source = EcommerceRemoteDataSource(dio, cookieJar);
      await source.addCartItem(8, 2, variantId: 22);
      await source.updateCartItem(11, 3, variantId: 22);
      await source.removeCartItem(11, variantId: 22);
      final mutations = requests
          .where((request) => request.path != '/sanctum/csrf-cookie')
          .toList();
      expect(mutations[0].data, {
        'item_id': 8,
        'variant_id': 22,
        'quantity': 2,
      });
      expect(mutations[1].path, '/api/cart/items/11');
      expect(mutations[1].data, {'quantity': 3, 'variant_id': 22});
      expect(mutations[2].path, '/api/cart/items/11');
      expect(mutations[2].queryParameters['variant_id'], 22);
    },
  );

  test(
    'catalog loading follows Laravel pagination and preserves max_stock',
    () async {
      final requests = <RequestOptions>[];
      final cookieJar = CookieJar();
      final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            requests.add(options);
            final page = options.queryParameters['page'];
            final id = page == 1 ? 8 : 9;
            handler.resolve(
              Response(
                requestOptions: options,
                data: {
                  'data': [_item(id)],
                  'meta': {'last_page': 2},
                },
              ),
            );
          },
        ),
      );

      final items = await EcommerceRemoteDataSource(
        dio,
        cookieJar,
      ).getShopItems();

      expect(items.map((item) => item.id), [8, 9]);
      expect(items.first.maxStock, 4);
      expect(items.first.imageUrl, 'https://example.test/book.png');
      expect(requests.map((request) => request.path), [
        '/api/items',
        '/api/items',
      ]);
      expect(requests.map((request) => request.queryParameters['page']), [
        1,
        2,
      ]);
      expect(requests.first.queryParameters['per_page'], 50);
    },
  );

  test(
    'local image URLs use the configured API host for catalog and cart',
    () async {
      final cookieJar = CookieJar();
      final dio = Dio(BaseOptions(baseUrl: 'http://thaws-mac-mini.local:8000'));
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            final data = options.path == '/api/items'
                ? {
                    'data': [_item(8, imageUrl: _localImageUrl)],
                    'meta': {'last_page': 1},
                  }
                : {
                    'data': {
                      'id': 5,
                      'items': [
                        {
                          'item_id': 8,
                          'name': 'Core Textbook',
                          'category': 'Textbooks',
                          'image_url': _localImageUrl,
                          'is_active': true,
                          'max_stock': 4,
                          'unit_price': 3500,
                          'quantity': 1,
                          'subtotal': 3500,
                        },
                      ],
                      'subtotal': 3500,
                    },
                  };
            handler.resolve(Response(requestOptions: options, data: data));
          },
        ),
      );

      final source = EcommerceRemoteDataSource(dio, cookieJar);
      final items = await source.getShopItems();
      final cart = await source.getCart();

      expect(
        items.single.imageUrl,
        'http://thaws-mac-mini.local:8000/storage/items/book.jpg',
      );
      expect(
        cart.items.single.imageUrl,
        'http://thaws-mac-mini.local:8000/storage/items/book.jpg',
      );
    },
  );

  test(
    'add to cart initializes CSRF and sends token to the Laravel endpoint',
    () async {
      final requests = <RequestOptions>[];
      final cookieJar = CookieJar();
      final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
      dio.interceptors.add(CookieManager(cookieJar));
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) async {
            requests.add(options);
            if (options.uri.path == '/sanctum/csrf-cookie') {
              await cookieJar.saveFromResponse(options.uri, [
                Cookie.fromSetCookieValue(
                  'XSRF-TOKEN=csrf%3Dtoken%2B; Path=/; SameSite=Lax',
                ),
              ]);
              handler.resolve(
                Response<void>(requestOptions: options, statusCode: 204),
              );
              return;
            }
            handler.resolve(
              Response(
                requestOptions: options,
                data: {
                  'data': {'id': 4, 'items': [], 'subtotal': 0},
                },
              ),
            );
          },
        ),
      );

      final cart = await EcommerceRemoteDataSource(
        dio,
        cookieJar,
      ).addCartItem(8, 2);

      expect(requests.map((request) => request.uri.path), [
        '/sanctum/csrf-cookie',
        '/api/cart/items',
      ]);
      expect(requests.last.method, 'POST');
      expect(requests.last.data, {'item_id': 8, 'quantity': 2});
      expect(requests.last.headers['X-XSRF-TOKEN'], 'csrf=token+');
      expect(cart.itemCount, 0);
    },
  );

  test(
    'payment slip submission initializes CSRF and preserves multipart data',
    () async {
      final requests = <RequestOptions>[];
      final cookieJar = CookieJar();
      final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
      dio.interceptors.add(CookieManager(cookieJar));
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) async {
            requests.add(options);
            if (options.uri.path == '/sanctum/csrf-cookie') {
              await cookieJar.saveFromResponse(options.uri, [
                Cookie.fromSetCookieValue(
                  'XSRF-TOKEN=csrf-value; Path=/; SameSite=Lax',
                ),
              ]);
              handler.resolve(
                Response<void>(requestOptions: options, statusCode: 204),
              );
              return;
            }
            if (options.uri.path == '/api/orders/13/payment') {
              handler.resolve(
                Response<void>(requestOptions: options, statusCode: 200),
              );
              return;
            }
            handler.resolve(
              Response(
                requestOptions: options,
                data: {
                  'data': {
                    'id': 13,
                    'order_number': 'DSF-ORDER-0013',
                    'delivery_name': 'Aung Aung',
                    'phone': '09123456789',
                    'address': '12 Main Street',
                    'township': 'Sanchaung',
                    'subtotal': 7000,
                    'total_amount': 7000,
                    'status': 'payment_submitted',
                    'rejection_reason': null,
                    'created_at': '2026-12-05T10:00:00Z',
                    'items': [],
                    'payments': [],
                  },
                },
              ),
            );
          },
        ),
      );

      final order = await EcommerceRemoteDataSource(dio, cookieJar)
          .submitPayment(
            orderId: 13,
            paymentMethodId: 2,
            amount: 7000,
            slipBytes: Uint8List.fromList([1, 2, 3]),
            fileName: 'receipt.jpg',
          );

      final paymentRequest = requests[1];
      final form = paymentRequest.data as FormData;
      expect(requests.map((request) => request.uri.path), [
        '/sanctum/csrf-cookie',
        '/api/orders/13/payment',
        '/api/orders/13',
      ]);
      expect(paymentRequest.headers['X-XSRF-TOKEN'], 'csrf-value');
      expect(paymentRequest.sendTimeout, const Duration(seconds: 10));
      expect(paymentRequest.receiveTimeout, const Duration(seconds: 10));
      expect(form.fields.map((field) => field.key), [
        'payment_method_id',
        'amount',
      ]);
      expect(form.fields.map((field) => field.value), ['2', '7000']);
      expect(form.files.single.key, 'slip');
      expect(form.files.single.value.filename, 'receipt.jpg');
      expect(form.boundary, isNotEmpty);
      expect(order.id, 13);
    },
  );

  test('payment slip send timeouts report a retryable timeout', () async {
    final cookieJar = CookieJar();
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
    dio.interceptors.add(CookieManager(cookieJar));
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          if (options.uri.path == '/sanctum/csrf-cookie') {
            await cookieJar.saveFromResponse(options.uri, [
              Cookie.fromSetCookieValue(
                'XSRF-TOKEN=csrf-value; Path=/; SameSite=Lax',
              ),
            ]);
            handler.resolve(
              Response<void>(requestOptions: options, statusCode: 204),
            );
            return;
          }
          handler.reject(
            DioException(
              requestOptions: options,
              type: DioExceptionType.sendTimeout,
            ),
          );
        },
      ),
    );

    await expectLater(
      EcommerceRemoteDataSource(dio, cookieJar).submitPayment(
        orderId: 13,
        paymentMethodId: 2,
        amount: 7000,
        slipBytes: Uint8List.fromList([1, 2, 3]),
        fileName: 'receipt.jpg',
      ),
      throwsA(
        isA<CommerceFailure>().having(
          (failure) => failure.message,
          'message',
          'The request timed out. Check your connection and retry.',
        ),
      ),
    );
  });

  test('validation errors expose safe message and field details', () async {
    final cookieJar = CookieJar();
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
    dio.interceptors.add(CookieManager(cookieJar));
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          if (options.uri.path == '/sanctum/csrf-cookie') {
            await cookieJar.saveFromResponse(options.uri, [
              Cookie.fromSetCookieValue(
                'XSRF-TOKEN=csrf-value; Path=/; SameSite=Lax',
              ),
            ]);
            handler.resolve(
              Response<void>(requestOptions: options, statusCode: 204),
            );
            return;
          }
          handler.reject(
            DioException(
              requestOptions: options,
              response: Response(
                requestOptions: options,
                statusCode: 422,
                data: {
                  'message': 'The given data was invalid.',
                  'errors': {
                    'quantity': ['Only 2 items are available.'],
                  },
                },
              ),
            ),
          );
        },
      ),
    );

    await expectLater(
      EcommerceRemoteDataSource(dio, cookieJar).addCartItem(8, 3),
      throwsA(
        isA<CommerceFailure>()
            .having(
              (failure) => failure.message,
              'message',
              'Only 2 items are available.',
            )
            .having(
              (failure) => failure.firstFieldError('quantity'),
              'quantity error',
              'Only 2 items are available.',
            ),
      ),
    );
  });
}

const _localImageUrl = 'http://localhost:8000/storage/items/book.jpg';

Map<String, Object?> _item(
  int id, {
  String imageUrl = 'https://example.test/book.png',
}) => {
  'id': id,
  'name': 'Core Textbook',
  'category': 'Textbooks',
  'description': 'Description',
  'price': 3500,
  'image_url': imageUrl,
  'max_stock': 4,
};
