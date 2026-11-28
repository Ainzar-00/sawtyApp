import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/entities/notification_entity.dart';

class NotificationsApi {
  final ApiClient _client;

  NotificationsApi(this._client);

  Future<Map<String, dynamic>> getNotifications({int page = 1, int limit = 20}) async {
    final response = await _client.get(
      ApiEndpoints.notifications,
      queryParameters: {'page': page, 'limit': limit},
    );
    final data = response.data['data'] as Map<String, dynamic>;
    final rawList = data['notifications'] as List<dynamic>? ?? [];
    final notifications = rawList
        .map((n) => NotificationEntity.fromJson(n as Map<String, dynamic>))
        .toList();
    final unreadCount = data['unreadCount'] as int? ?? 0;
    return {
      'notifications': notifications,
      'unreadCount': unreadCount,
    };
  }

  Future<int> getUnreadCount() async {
    final response = await _client.get('${ApiEndpoints.notifications}/unread-count');
    final data = response.data['data'] as Map<String, dynamic>;
    return data['count'] as int? ?? 0;
  }

  Future<void> markRead(String id) async {
    await _client.patch(ApiEndpoints.notificationMarkRead(id));
  }

  Future<void> markAllRead() async {
    await _client.patch(ApiEndpoints.notificationsMarkAllRead);
  }

  Future<void> deleteNotification(String id) async {
    await _client.delete('${ApiEndpoints.notifications}/$id');
  }
}
