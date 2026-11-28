abstract class NotificationsRepository {
  Future<Map<String, dynamic>> getNotifications({int page = 1, int limit = 20});
  Future<int> getUnreadCount();
  Future<void> markRead(String id);
  Future<void> markAllRead();
  Future<void> deleteNotification(String id);
}
