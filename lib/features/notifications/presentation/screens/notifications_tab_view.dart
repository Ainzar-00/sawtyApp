import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/repositories/notifications_repository_impl.dart';
import '../../domain/entities/notification_entity.dart';

class NotificationsTabView extends ConsumerStatefulWidget {
  const NotificationsTabView({super.key});

  @override
  ConsumerState<NotificationsTabView> createState() => _NotificationsTabViewState();
}

class _NotificationsTabViewState extends ConsumerState<NotificationsTabView> {
  List<NotificationEntity> _notifications = [];
  bool _isLoading = true;
  int _unreadCount = 0;

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    setState(() => _isLoading = true);
    try {
      final repo = ref.read(notificationsRepositoryProvider);
      final result = await repo.getNotifications();
      if (mounted) {
        setState(() {
          _notifications = result['notifications'] as List<NotificationEntity>;
          _unreadCount = result['unreadCount'] as int? ?? 0;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _markAllRead() async {
    try {
      final repo = ref.read(notificationsRepositoryProvider);
      await repo.markAllRead();
      setState(() {
        _notifications = _notifications.map((n) => n.copyWith(isRead: true)).toList();
        _unreadCount = 0;
      });
    } catch (_) {}
  }

  Future<void> _markRead(NotificationEntity notif) async {
    if (notif.isRead) return;
    try {
      final repo = ref.read(notificationsRepositoryProvider);
      await repo.markRead(notif.id);
      setState(() {
        _notifications = _notifications.map((n) => n.id == notif.id ? n.copyWith(isRead: true) : n).toList();
        if (_unreadCount > 0) _unreadCount -= 1;
      });
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (_notifications.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '$_unreadCount non lue(s)',
                  style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.textSecondary, fontSize: 13),
                ),
                TextButton(
                  onPressed: _unreadCount > 0 ? _markAllRead : null,
                  child: const Text('Tout marquer comme lu'),
                ),
              ],
            ),
          ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _loadNotifications,
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _notifications.isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.notifications_none_rounded, size: 56, color: AppColors.textMuted),
                            SizedBox(height: 16),
                            Text('Aucune notification pour le moment', style: TextStyle(color: AppColors.textSecondary)),
                          ],
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        itemCount: _notifications.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final notif = _notifications[index];
                          return Card(
                            color: notif.isRead ? AppColors.surface : AppColors.secondary.withValues(alpha: 0.05),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: BorderSide(
                                color: notif.isRead ? AppColors.border : AppColors.secondary.withValues(alpha: 0.3),
                              ),
                            ),
                            child: ListTile(
                              onTap: () => _markRead(notif),
                              leading: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: notif.isRead
                                      ? AppColors.surfaceVariant
                                      : AppColors.secondary.withValues(alpha: 0.15),
                                ),
                                child: Icon(
                                  Icons.notifications_active_outlined,
                                  color: notif.isRead ? AppColors.textMuted : AppColors.secondary,
                                  size: 20,
                                ),
                              ),
                              title: Text(
                                notif.title,
                                style: TextStyle(
                                  fontWeight: notif.isRead ? FontWeight.w500 : FontWeight.w700,
                                  fontSize: 14,
                                ),
                              ),
                              subtitle: Text(
                                notif.message,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 12),
                              ),
                              trailing: notif.isRead
                                  ? null
                                  : Container(
                                      width: 8,
                                      height: 8,
                                      decoration: const BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: AppColors.secondary,
                                      ),
                                    ),
                            ),
                          );
                        },
                      ),
          ),
        ),
      ],
    );
  }
}
