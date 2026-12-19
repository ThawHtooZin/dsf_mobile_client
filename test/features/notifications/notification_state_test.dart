import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dhamma_school_foundation/features/auth/domain/entities/auth_user.dart';
import 'package:dhamma_school_foundation/features/auth/presentation/providers/auth_state_provider.dart';
import 'package:dhamma_school_foundation/features/notifications/domain/entities/notification_models.dart';
import 'package:dhamma_school_foundation/features/notifications/domain/repositories/notification_repository.dart';
import 'package:dhamma_school_foundation/features/notifications/notification_dependencies.dart';
import 'package:dhamma_school_foundation/features/notifications/presentation/providers/notification_provider.dart';

class TestNoticeAuth extends AuthStateController {
  @override
  Future<AuthUser?> build() async =>
      const AuthUser(id: 1, name: 'One', email: 'one@example.com');
  void switchUser() => state = const AsyncData(
    AuthUser(id: 2, name: 'Two', email: 'two@example.com'),
  );
}

class TestNotices implements NotificationRepository {
  bool failRead = true;
  bool read = false;
  @override
  Future<NoticePage> list(int page) async => NoticePage(
    [
      DonationNotice(
        id: page.toString(),
        createdAt: DateTime(2026),
        type: 'donation_status',
        status: 'pending',
        readAt: page == 1 && read ? DateTime(2026) : null,
      ),
    ],
    page,
    2,
  );
  @override
  Future<DateTime> markRead(String id) async {
    if (failRead) throw const NotificationFailure(500);
    read = true;
    return DateTime(2026);
  }
}

class QueuedNotices extends TestNotices {
  final calls = <String>[];
  final first = Completer<DateTime>();

  @override
  Future<DateTime> markRead(String id) async {
    calls.add(id);
    if (id == '1') return first.future;
    return DateTime(2026);
  }
}

Future<void> settle() async {
  for (var i = 0; i < 8; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('serializes read requests for different notices', () async {
    final repo = QueuedNotices();
    final container = ProviderContainer(
      overrides: [
        authStateProvider.overrideWith(TestNoticeAuth.new),
        notificationRepositoryProvider.overrideWithValue(repo),
      ],
    );
    addTearDown(container.dispose);
    await container.read(authStateProvider.future);
    final controller = container.read(notificationInboxProvider.notifier);
    await settle();
    await controller.loadMore();
    final first = controller.markRead('1');
    final second = controller.markRead('2');
    await settle();
    expect(repo.calls, ['1']);
    repo.first.complete(DateTime(2026));
    await Future.wait([first, second]);
    expect(repo.calls, ['1', '2']);
  });

  test('counts pages and only marks read after success', () async {
    final repo = TestNotices();
    final container = ProviderContainer(
      overrides: [
        authStateProvider.overrideWith(TestNoticeAuth.new),
        notificationRepositoryProvider.overrideWithValue(repo),
      ],
    );
    addTearDown(container.dispose);
    await container.read(authStateProvider.future);
    final controller = container.read(notificationInboxProvider.notifier);
    await settle();
    expect(container.read(notificationInboxProvider).unreadCount, 2);
    await controller.markRead('1');
    expect(
      container.read(notificationInboxProvider).items.first.unread,
      isTrue,
    );
    repo.failRead = false;
    await controller.markRead('1');
    await settle();
    expect(
      container.read(notificationInboxProvider).items.first.unread,
      isFalse,
    );
    expect(container.read(notificationInboxProvider).unreadCount, 1);
    await controller.loadMore();
    expect(container.read(notificationInboxProvider).items, hasLength(2));
    container.read(authStateProvider.notifier);
    (container.read(authStateProvider.notifier) as TestNoticeAuth).switchUser();
    expect(container.read(notificationInboxProvider).userId, 2);
    expect(container.read(notificationInboxProvider).items, isEmpty);
    await settle();
  });
}
