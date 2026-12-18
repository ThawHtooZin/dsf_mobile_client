import 'dart:typed_data';

import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';

import '../../../../core/network/csrf_token_manager.dart';
import '../../domain/entities/commerce_models.dart';
import '../../domain/failures/commerce_failure.dart';

class EcommerceRemoteDataSource {
  const EcommerceRemoteDataSource(this._dio, this._cookieJar);

  final Dio _dio;
  final CookieJar _cookieJar;

  Future<List<ShopItem>> getShopItems() => _run(() async {
    final items = <ShopItem>[];
    var page = 1;
    var lastPage = 1;

    do {
      final response = await _dio.get<Object?>(
        '/api/items',
        queryParameters: {'page': page, 'per_page': 50},
      );
      final payload = _map(response.data);
      final data = payload['data'];
      final meta = _map(payload['meta']);
      if (data is! List) {
        throw const FormatException('The item list is invalid.');
      }
      items.addAll(data.map((item) => _shopItem(_map(item))));
      lastPage = _integer(meta['last_page']) ?? page;
      page++;
    } while (page <= lastPage);

    return items;
  });

  Future<ShopItem> getShopItem(int itemId) => _run(() async {
    final response = await _dio.get<Object?>('/api/items/$itemId');
    return _shopItem(_map(_map(response.data)['data']));
  });

  Future<List<ShopCategory>> getCategories() => _run(() async {
    final response = await _dio.get<Object?>('/api/categories');
    final data = _map(response.data)['data'];
    if (data is! List) throw const FormatException('Invalid categories.');
    return data.map((entry) {
      final category = _map(entry);
      return ShopCategory.fromJson({
        ...category,
        'image_url': _resolveImageUrl(category['image_url']),
      });
    }).toList();
  });

  Future<Cart> getCart() => _run(() async {
    final response = await _dio.get<Object?>('/api/cart');
    return _cart(_map(_map(response.data)['data']));
  });

  Future<Cart> addCartItem(int itemId, int quantity, {int? variantId}) =>
      _run(() async {
        final response = await _dio.post<Object?>(
          '/api/cart/items',
          data: {
            'item_id': itemId,
            'quantity': quantity,
            if (variantId != null) 'variant_id': variantId,
          },
          options: await _stateChangingOptions(),
        );
        return _cart(_map(_map(response.data)['data']));
      });

  Future<Cart> updateCartItem(int lineId, int quantity, {int? variantId}) =>
      _run(() async {
        final response = await _dio.patch<Object?>(
          '/api/cart/items/$lineId',
          data: {
            'quantity': quantity,
            if (variantId != null) 'variant_id': variantId,
          },
          options: await _stateChangingOptions(),
        );
        return _cart(_map(_map(response.data)['data']));
      });

  Future<Cart> removeCartItem(int lineId, {int? variantId}) => _run(() async {
    final response = await _dio.delete<Object?>(
      '/api/cart/items/$lineId',
      queryParameters: {if (variantId != null) 'variant_id': variantId},
      options: await _stateChangingOptions(),
    );
    return _cart(_map(_map(response.data)['data']));
  });

  Future<Cart> clearCart() => _run(() async {
    final response = await _dio.delete<Object?>(
      '/api/cart',
      options: await _stateChangingOptions(),
    );
    return _cart(_map(_map(response.data)['data']));
  });

  Future<ShopOrder> checkout(Map<String, String> delivery) => _run(() async {
    final response = await _dio.post<Object?>(
      '/api/checkout',
      data: delivery,
      options: await _stateChangingOptions(),
    );
    return ShopOrder.fromJson(_map(_map(response.data)['data']));
  });

  Future<List<PaymentMethod>> getPaymentMethods() => _run(() async {
    final methods = <PaymentMethod>[];
    var page = 1;
    var lastPage = 1;

    do {
      final response = await _dio.get<Object?>(
        '/api/payment-methods',
        queryParameters: {'page': page, 'per_page': 50},
      );
      final payload = _map(response.data);
      final data = payload['data'];
      if (data is! List) {
        throw const FormatException('The payment method list is invalid.');
      }
      methods.addAll(
        data
            .map(_map)
            .where((method) => method['available'] != false)
            .map(PaymentMethod.fromJson),
      );
      lastPage = _integer(_map(payload['meta'])['last_page']) ?? page;
      page++;
    } while (page <= lastPage);

    return methods;
  });

  Future<ShopOrder> getOrder(int orderId) => _run(() async {
    final response = await _dio.get<Object?>('/api/orders/$orderId');
    return ShopOrder.fromJson(_map(_map(response.data)['data']));
  });

  Future<OrdersPage> getOrders(int page) => _run(() async {
    final response = await _dio.get<Object?>(
      '/api/orders',
      queryParameters: {'page': page},
    );
    final payload = _map(response.data);
    final data = payload['data'];
    if (data is! List) {
      throw const FormatException('The order list is invalid.');
    }
    final meta = _map(payload['meta']);
    return OrdersPage(
      orders: data.map((order) => ShopOrder.fromJson(_map(order))).toList(),
      currentPage: _integer(meta['current_page']) ?? page,
      lastPage: _integer(meta['last_page']) ?? page,
    );
  });

  Future<void> cancelOrder(int orderId) => _run(() async {
    await _dio.post<Object?>(
      '/api/orders/$orderId/cancel',
      options: await _stateChangingOptions(),
    );
  });

  Future<ShopOrder> submitPayment({
    required int orderId,
    required int paymentMethodId,
    required int amount,
    required Uint8List slipBytes,
    required String fileName,
  }) => _run(() async {
    final form = FormData.fromMap({
      'payment_method_id': '$paymentMethodId',
      'amount': '$amount',
      'slip': MultipartFile.fromBytes(slipBytes, filename: fileName),
    });
    await _dio.post<Object?>(
      '/api/orders/$orderId/payment',
      data: form,
      options: await _stateChangingOptions(
        contentType: Headers.multipartFormDataContentType,
        sendTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
      ),
    );
    final response = await _dio.get<Object?>('/api/orders/$orderId');
    return ShopOrder.fromJson(_map(_map(response.data)['data']));
  });

  Future<Uint8List> getPaymentSlip(int orderId, int paymentId) =>
      _run(() async {
        final response = await _dio.get<List<int>>(
          '/api/orders/$orderId/payments/$paymentId/slip',
          options: Options(responseType: ResponseType.bytes),
        );
        final data = response.data;
        if (data == null || data.isEmpty) {
          throw const FormatException('The payment slip is unavailable.');
        }
        return Uint8List.fromList(data);
      });

  Future<T> _run<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on DioException catch (error) {
      throw _failure(error);
    } on FormatException {
      throw const CommerceFailure(
        message: 'The server returned an invalid response. Please try again.',
      );
    } on CsrfTokenException catch (error) {
      throw CommerceFailure(message: error.message);
    }
  }

  Future<Options> _stateChangingOptions({
    String contentType = Headers.jsonContentType,
    Duration? sendTimeout,
    Duration? receiveTimeout,
  }) async {
    final token = await CsrfTokenManager(
      dio: _dio,
      cookieJar: _cookieJar,
    ).prepareStateChangingRequest();
    return Options(
      contentType: contentType,
      sendTimeout: sendTimeout,
      receiveTimeout: receiveTimeout,
      headers: {'Accept': 'application/json', 'X-XSRF-TOKEN': token},
    );
  }

  CommerceFailure _failure(DioException error) {
    final statusCode = error.response?.statusCode;
    final body = error.response?.data;
    final data = body is Map ? _map(body) : const <String, dynamic>{};
    final fieldErrors = _fieldErrors(data['errors']);
    final validationMessage = fieldErrors.values
        .expand((messages) => messages)
        .firstOrNull;
    final responseMessage = data['message'];

    final message = statusCode == 401
        ? 'Please sign in again to continue.'
        : statusCode == 404
        ? 'This item or order is no longer available.'
        : validationMessage ??
              (responseMessage is String && responseMessage.isNotEmpty
                  ? responseMessage
                  : statusCode == null &&
                        (error.type == DioExceptionType.sendTimeout ||
                            error.type == DioExceptionType.receiveTimeout)
                  ? 'The request timed out. Check your connection and retry.'
                  : statusCode == null
                  ? 'Unable to reach the service. Check your connection and retry.'
                  : 'The request could not be completed. Please try again.');

    return CommerceFailure(
      message: message,
      statusCode: statusCode,
      fieldErrors: fieldErrors,
    );
  }

  Map<String, List<String>> _fieldErrors(Object? value) {
    if (value is! Map) {
      return const {};
    }

    final errors = <String, List<String>>{};
    for (final entry in value.entries) {
      if (entry.value is List) {
        final messages = (entry.value as List).whereType<String>().toList();
        if (messages.isNotEmpty) {
          errors['${entry.key}'] = messages;
        }
      } else if (entry.value is String) {
        errors['${entry.key}'] = [entry.value as String];
      }
    }
    return errors;
  }

  Map<String, dynamic> _map(Object? value) {
    if (value is Map<String, dynamic>) {
      return value;
    }
    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }
    throw const FormatException('The server response is not a JSON object.');
  }

  ShopItem _shopItem(Map<String, dynamic> json) {
    final variants = json['variants'];
    final options = json['options'];
    return ShopItem.fromJson({
      ...json,
      'image_url': _resolveImageUrl(json['image_url']),
      'thumbnail_url': _resolveImageUrl(json['thumbnail_url']),
      'zoom_url': _resolveImageUrl(json['zoom_url']),
      if (variants is List)
        'variants': variants.map((entry) {
          final variant = _map(entry);
          final images = variant['images'];
          final buttons = variant['button_images'];
          return {
            ...variant,
            if (images is List)
              'images': images.map((entry) {
                final image = _map(entry);
                return {
                  ...image,
                  'image_url': _resolveImageUrl(image['image_url']),
                  'thumbnail_url': _resolveImageUrl(image['thumbnail_url']),
                  'zoom_url': _resolveImageUrl(image['zoom_url']),
                };
              }).toList(),
            if (buttons is Map)
              'button_images': buttons.map(
                (key, value) => MapEntry(key, _resolveImageUrl(value)),
              ),
          };
        }).toList(),
      if (options is Map)
        'options': options.map((group, values) {
          if (values is! Map) return MapEntry(group, values);
          return MapEntry(
            group,
            values.map((name, value) {
              if (value is! Map) return MapEntry(name, value);
              return MapEntry(name, {
                ...value,
                'thumbnail_url': _resolveImageUrl(value['thumbnail_url']),
              });
            }),
          );
        }),
    });
  }

  Cart _cart(Map<String, dynamic> json) {
    final items = json['items'];
    if (items is! List) {
      throw const FormatException('The cart items are invalid.');
    }

    return Cart.fromJson({
      ...json,
      'items': items.map((item) {
        final line = _map(item);
        return {...line, 'image_url': _resolveImageUrl(line['image_url'])};
      }).toList(),
    });
  }

  Object? _resolveImageUrl(Object? value) {
    if (value is! String) {
      return value;
    }

    final imageUri = Uri.tryParse(value);
    final apiUri = Uri.tryParse(_dio.options.baseUrl);
    if (imageUri != null &&
        apiUri != null &&
        value.isNotEmpty &&
        !imageUri.hasScheme &&
        !imageUri.hasAuthority) {
      return apiUri.resolveUri(imageUri).toString();
    }
    if (imageUri == null ||
        apiUri == null ||
        !imageUri.hasAuthority ||
        !_isLoopbackHost(imageUri.host) ||
        _isLoopbackHost(apiUri.host)) {
      return value;
    }

    return Uri(
      scheme: apiUri.scheme,
      host: apiUri.host,
      port: apiUri.hasPort ? apiUri.port : null,
      path: imageUri.path,
      query: imageUri.hasQuery ? imageUri.query : null,
      fragment: imageUri.hasFragment ? imageUri.fragment : null,
    ).toString();
  }

  bool _isLoopbackHost(String host) {
    return const {'localhost', '127.0.0.1', '::1'}.contains(host.toLowerCase());
  }

  int? _integer(Object? value) {
    if (value is int) {
      return value;
    }
    if (value is num && value.isFinite && value == value.roundToDouble()) {
      return value.toInt();
    }
    return null;
  }
}
