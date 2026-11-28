import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/repositories/notifications_repository.dart';
import '../api/notifications_api.dart';

final notificationsApiProvider = Provider<NotificationsApi>((ref) {
  return NotificationsApi(ref.watch(apiClientProvider));
});

final notificationsRepositoryProvider = Provider<NotificationsRepository>((ref) {
  return NotificationsRepositoryImpl(ref.watch(notificationsApiProvider));
});

class NotificationsRepositoryImpl implements NotificationsRepository {
  final NotificationsApi _api;

  NotificationsRepositoryImpl(this._api);

  @override
  Future<Map<String, dynamic>> getNotifications({int page = 1, int limit = 20}) {
    return _api.getNotifications(page: page, limit: limit);
  }

  @override
  Future<int> getUnreadCount() {
    return _api.getUnreadCount();
  }

  @override
  Future<void> markRead(String id) {
    return _api.markRead(id);
  }

  @override
  Future<void> markAllRead() {
    return _api.markAllRead();
  }

  @override
  Future<void> deleteNotification(String id) {
    return _api.deleteNotification(id);
  }
}
