import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const loadingDeadline = Duration(seconds: 10);
final _loadingTokenKey = Object();

/// Shares a deadline across requests belonging to one load, including paging
/// and CSRF setup. The token also stops requests still running at the deadline.
CancelToken? get currentLoadingToken =>
    Zone.current[_loadingTokenKey] as CancelToken?;

Future<T> withLoadingDeadline<T>(Future<T> Function() load, {Ref? ref}) {
  if (currentLoadingToken != null) return Future<T>.sync(load);
  final token = CancelToken();
  final future = runZoned(
    () => Future<T>.sync(load),
    zoneValues: {_loadingTokenKey: token},
  );
  final result = Completer<T>();
  void Function()? removeDisposeListener;
  final timer = Timer(loadingDeadline, () {
    removeDisposeListener?.call();
    token.cancel('Loading deadline exceeded');
    result.completeError(
      TimeoutException('Loading deadline exceeded', loadingDeadline),
    );
  });
  removeDisposeListener = ref?.onDispose(() {
    if (result.isCompleted) return;
    timer.cancel();
    token.cancel('Loading disposed');
    result.completeError(StateError('Loading disposed'));
  });
  future.then(
    (value) {
      if (result.isCompleted) return;
      timer.cancel();
      removeDisposeListener?.call();
      result.complete(value);
    },
    onError: (Object error, StackTrace stackTrace) {
      if (result.isCompleted) return;
      timer.cancel();
      removeDisposeListener?.call();
      result.completeError(error, stackTrace);
    },
  );
  return result.future;
}

Future<T> withLoadingDeadlineFor<T>(Ref ref, Future<T> Function() load) =>
    withLoadingDeadline(load, ref: ref);

/// Loading errors are presented with an explicit retry action.
Duration? noLoadingRetry(int retryCount, Object error) => null;
