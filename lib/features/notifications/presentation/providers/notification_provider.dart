import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/loading_deadline.dart';
import '../../../auth/presentation/providers/auth_state_provider.dart';
import '../../domain/entities/notification_models.dart';
import '../../domain/repositories/notification_repository.dart';
import '../../notification_dependencies.dart';

class NotificationInboxState {
  const NotificationInboxState({
    this.userId,
    this.items = const [],
    this.page = 0,
    this.lastPage = 0,
    this.loading = false,
    this.loadingMore = false,
    this.unreadCount,
    this.hasUnread = false,
    this.error,
    this.reading = const {},
  });
  final int? userId, unreadCount;
  final List<DonationNotice> items;
  final int page, lastPage;
  final bool loading, loadingMore, hasUnread;
  final String? error;
  final Set<String> reading;

  NotificationInboxState copyWith({
    List<DonationNotice>? items,
    int? page,
    int? lastPage,
    bool? loading,
    bool? loadingMore,
    int? unreadCount,
    bool? hasUnread,
    String? error,
    Set<String>? reading,
    bool clearError = false,
    bool clearCount = false,
  }) => NotificationInboxState(
    userId: userId,
    items: items ?? this.items,
    page: page ?? this.page,
    lastPage: lastPage ?? this.lastPage,
    loading: loading ?? this.loading,
    loadingMore: loadingMore ?? this.loadingMore,
    unreadCount: clearCount ? null : unreadCount ?? this.unreadCount,
    hasUnread: hasUnread ?? this.hasUnread,
    error: clearError ? null : error ?? this.error,
    reading: reading ?? this.reading,
  );
}

final notificationInboxProvider =
    NotifierProvider<NotificationInboxController, NotificationInboxState>(
      NotificationInboxController.new,
    );

class NotificationInboxController extends Notifier<NotificationInboxState> {
  int _generation = 0;
  int _scanVersion = 0;
  int _pageVersion = 0;
  Future<void> _readQueue = Future<void>.value();
  final Map<String, DateTime> _confirmedReads = {};

  @override
  NotificationInboxState build() {
    final user = ref.watch(authStateProvider).asData?.value;
    final generation = ++_generation;
    _confirmedReads.clear();
    _readQueue = Future<void>.value();
    if (user != null) {
      final lifecycle = AppLifecycleListener(
        onResume: () {
          if (ref.mounted && generation == _generation) unawaited(refresh());
        },
      );
      ref.onDispose(() {
        lifecycle.dispose();
        _generation++;
      });
      scheduleMicrotask(() {
        if (ref.mounted && generation == _generation) unawaited(refresh());
      });
    }
    return NotificationInboxState(userId: user?.id);
  }

  bool _current(int generation) => ref.mounted && generation == _generation;

  List<DonationNotice> _merge(List<DonationNotice> items) {
    final unique = <String, DonationNotice>{};
    for (final item in items) {
      final read = _confirmedReads[item.id];
      unique[item.id] = read != null && item.unread
          ? item.markedRead(read)
          : item;
    }
    return unique.values.toList();
  }

  Future<void> refresh() async {
    if (state.userId == null || state.loading) return;
    final generation = _generation;
    final scan = ++_scanVersion;
    _pageVersion++;
    state = state.copyWith(
      loading: true,
      loadingMore: false,
      clearError: true,
      clearCount: true,
    );
    try {
      final first = await withLoadingDeadlineFor(
        ref,
        () => ref.read(notificationRepositoryProvider).list(1),
      );
      if (!_current(generation)) return;
      final items = _merge(first.items);
      state = state.copyWith(
        items: items,
        page: first.page,
        lastPage: first.lastPage,
        loading: false,
        loadingMore: false,
        hasUnread: items.any((n) => n.unread),
      );
      unawaited(_countAll(first, generation, scan));
    } catch (e) {
      if (!_current(generation)) return;
      state = state.copyWith(
        loading: false,
        error: e is NotificationFailure && e.status == 401 ? 'auth' : 'load',
      );
    }
  }

  Future<void> _countAll(NoticePage first, int generation, int scan) async {
    final notices = {for (final item in first.items) item.id: item};
    try {
      for (var page = 2; page <= first.lastPage; page++) {
        if (!_current(generation) || scan != _scanVersion) return;
        final next = await withLoadingDeadlineFor(
          ref,
          () => ref.read(notificationRepositoryProvider).list(page),
        );
        if (!_current(generation) || scan != _scanVersion) return;
        for (final item in next.items) {
          notices[item.id] = item;
        }
      }
      if (!_current(generation) || scan != _scanVersion) return;
      final count = _merge(
        notices.values.toList(),
      ).where((n) => n.unread).length;
      state = state.copyWith(unreadCount: count, hasUnread: count > 0);
    } catch (_) {
      if (_current(generation) && scan == _scanVersion) {
        state = state.copyWith(
          clearCount: true,
          hasUnread: state.items.any((n) => n.unread),
        );
      }
    }
  }

  Future<void> loadMore() async {
    if (state.userId == null ||
        state.loading ||
        state.loadingMore ||
        state.page >= state.lastPage) {
      return;
    }
    final generation = _generation;
    final page = state.page + 1;
    final version = _pageVersion;
    state = state.copyWith(loadingMore: true, clearError: true);
    try {
      final next = await withLoadingDeadlineFor(
        ref,
        () => ref.read(notificationRepositoryProvider).list(page),
      );
      if (!_current(generation) || version != _pageVersion) return;
      state = state.copyWith(
        items: _merge([...state.items, ...next.items]),
        page: next.page,
        lastPage: next.lastPage,
        loadingMore: false,
      );
    } catch (e) {
      if (_current(generation) && version == _pageVersion) {
        state = state.copyWith(
          loadingMore: false,
          error: e is NotificationFailure && e.status == 401
              ? 'auth'
              : 'loadMore',
        );
      }
    }
  }

  Future<void> markRead(String id) async {
    final item = state.items.where((n) => n.id == id).firstOrNull;
    if (item == null || !item.unread || state.reading.contains(id)) return;
    final generation = _generation;
    state = state.copyWith(reading: {...state.reading, id}, clearError: true);
    final request = _readQueue.then((_) => _performMarkRead(id, generation));
    _readQueue = request;
    await request;
  }

  Future<void> _performMarkRead(String id, int generation) async {
    if (!_current(generation)) return;
    try {
      final time = await withLoadingDeadlineFor(
        ref,
        () => ref.read(notificationRepositoryProvider).markRead(id),
      );
      if (!_current(generation)) return;
      _confirmedReads[id] = time;
      _scanVersion++;
      final items = _merge(state.items);
      final count = state.unreadCount;
      state = state.copyWith(
        items: items,
        reading: {...state.reading}..remove(id),
        unreadCount: count == null ? null : (count > 0 ? count - 1 : 0),
        hasUnread: items.any((n) => n.unread) || (count != null && count > 1),
      );
      // Rescan without dropping the current page or detail selection.
      unawaited(_rescan(generation, _scanVersion));
    } catch (e) {
      if (_current(generation)) {
        state = state.copyWith(
          reading: {...state.reading}..remove(id),
          error: e is NotificationFailure && e.status == 401 ? 'auth' : 'read',
        );
      }
    }
  }

  Future<void> _rescan(int generation, int scan) async {
    try {
      final first = await withLoadingDeadlineFor(
        ref,
        () => ref.read(notificationRepositoryProvider).list(1),
      );
      if (_current(generation) && scan == _scanVersion) {
        await _countAll(first, generation, scan);
      }
    } catch (_) {
      if (_current(generation) && scan == _scanVersion) {
        state = state.copyWith(clearCount: true);
      }
    }
  }
}
