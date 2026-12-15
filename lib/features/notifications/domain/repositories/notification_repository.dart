import '../entities/notification_models.dart';

abstract interface class NotificationRepository {
  Future<NoticePage> list(int page);
  Future<DateTime> markRead(String id);
}

class NotificationFailure implements Exception {
  const NotificationFailure(this.status);
  final int? status;
}
