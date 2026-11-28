import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/l10n/locale_provider.dart';
import '../../../../core/navigation/routes.dart';
import '../../../../core/network/socket_events.dart';
import '../../../../core/network/socket_service.dart';
import '../../../../core/theme/app_colors.dart';
import 'package:sawty/features/auth/presentation/providers/auth_notifier.dart';
import 'package:sawty/features/polls/presentation/screens/polls_tab_view.dart';
import 'package:sawty/features/petitions/presentation/screens/petitions_tab_view.dart';
import 'package:sawty/features/groups/presentation/screens/groups_tab_view.dart';
import 'package:sawty/features/notifications/presentation/screens/notifications_tab_view.dart';

class HomeShellScreen extends ConsumerStatefulWidget {
  const HomeShellScreen({super.key});

  @override
  ConsumerState<HomeShellScreen> createState() => _HomeShellScreenState();
}

class _HomeShellScreenState extends ConsumerState<HomeShellScreen>
    with SingleTickerProviderStateMixin {
  int _currentNavIndex = 0;
  int _unreadLiveNotifications = 0;
  late TabController _tabController;
  StreamSubscription<SocketNotificationEvent>? _notificationSub;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      // Lazily fetch fresh user data from server AFTER home is visible
      ref.read(authStateProvider.notifier).refreshUserFromServer();

      final socketService = ref.read(socketServiceProvider);
      _notificationSub = socketService.onNotificationNew.listen((event) {
        if (!mounted) return;
        setState(() {
          _unreadLiveNotifications += 1;
        });
        if (event.title.isNotEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                event.message.isNotEmpty
                    ? '${event.title} : ${event.message}'
                    : event.title,
              ),
              backgroundColor: AppColors.primary,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      });
    });
  }

  @override
  void dispose() {
    _notificationSub?.cancel();
    _tabController.dispose();
    super.dispose();
  }

  void _showCreateOptions(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 20),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withAlpha(20),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.poll_rounded, color: AppColors.primary),
                  ),
                  title: Text(
                    l10n.poll_createTitle,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: const Text(
                    'Rédaction manuelle ou suggérée par l\'IA',
                    style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    context.push(AppRoutes.createPoll);
                  },
                ),
                const SizedBox(height: 8),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.secondary.withAlpha(25),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.history_edu_rounded, color: AppColors.secondary),
                  ),
                  title: Text(
                    l10n.petition_createTitle,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: const Text(
                    'Rédaction manuelle ou suggérée par l\'IA',
                    style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    context.push(AppRoutes.createPetition);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final currentLocale = ref.watch(localeProvider);
    final authState = ref.watch(authStateProvider);
    final user = authState.user;

    // Keep Socket.IO lifecycle synchronized with auth state while inside HomeShellScreen
    ref.watch(socketLifecycleProvider);
    final socketStatus = ref.watch(socketConnectionStatusProvider).valueOrNull ??
        SocketConnectionStatus.disconnected;

    final Color statusColor;
    final String statusTooltip;
    switch (socketStatus) {
      case SocketConnectionStatus.connected:
        statusColor = AppColors.success;
        statusTooltip = l10n.realtime_connected;
      case SocketConnectionStatus.connecting:
      case SocketConnectionStatus.reconnecting:
        statusColor = AppColors.warning;
        statusTooltip = l10n.realtime_reconnecting;
      case SocketConnectionStatus.disconnected:
      case SocketConnectionStatus.error:
        statusColor = AppColors.textMuted;
        statusTooltip = l10n.realtime_disconnected;
    }

    return Scaffold(
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.all(10.0),
          child: Image.asset('assets/images/logo.png', fit: BoxFit.contain),
        ),
        title: Text(
          l10n.appName,
          style: const TextStyle(
            fontWeight: FontWeight.w800,
            color: AppColors.primary,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search_rounded, color: AppColors.primary),
            tooltip: l10n.common_search,
            onPressed: () => context.push(AppRoutes.search),
          ),
          Tooltip(
            message: statusTooltip,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6.0),
              child: Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: statusColor,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.language_rounded, color: AppColors.primary),
            initialValue: currentLocale.languageCode,
            onSelected: (code) {
              ref.read(localeProvider.notifier).setLocale(Locale(code));
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'fr', child: Text('Français')),
              const PopupMenuItem(value: 'ar', child: Text('العربية')),
              const PopupMenuItem(value: 'en', child: Text('English')),
            ],
          ),
          const SizedBox(width: 8),
        ],
        bottom: _currentNavIndex == 0
            ? TabBar(
                controller: _tabController,
                tabs: [
                  Tab(text: l10n.nav_polls),
                  Tab(text: l10n.nav_petitions),
                ],
              )
            : null,
      ),
      body: IndexedStack(
        index: _currentNavIndex,
        children: [
          // Tab 0: Home with Polls | Petitions
          TabBarView(
            controller: _tabController,
            children: const [
              PollsTabView(),
              PetitionsTabView(),
            ],
          ),
          // Tab 1: Groups
          const GroupsTabView(),
          // Tab 2: Notifications
          const NotificationsTabView(),
          // Tab 3: Profile & Settings
          SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 24.0),
            child: Column(
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      user != null && user.firstName.isNotEmpty
                          ? user.firstName.substring(0, 1).toUpperCase()
                          : 'S',
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  user?.fullName.isNotEmpty == true ? user!.fullName : 'Citoyen SAWTY',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '@${user?.username ?? 'utilisateur'} • ${user?.email ?? ''}',
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () => context.push(AppRoutes.editProfile),
                  icon: const Icon(Icons.edit_outlined, size: 16),
                  label: const Text('Modifier le profil'),
                ),
                const SizedBox(height: 20),
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.article_outlined, color: AppColors.primary),
                        title: const Text('Mon contenu citoyen'),
                        subtitle: const Text('Mes sondages & pétitions créés'),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => context.push(AppRoutes.myContent),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.lock_reset_rounded, color: AppColors.primary),
                        title: const Text('Sécurité'),
                        subtitle: const Text('Changer de mot de passe'),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => context.push(AppRoutes.changePassword),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.settings_outlined, color: AppColors.primary),
                        title: Text(l10n.profile_settings),
                        subtitle: const Text('Langue et paramètres'),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => context.push(AppRoutes.settings),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.shield_outlined, color: AppColors.primary),
                        title: const Text('Rôle'),
                        subtitle: Text(user?.globalRole == 'admin' ? 'Administrateur' : 'Citoyen'),
                      ),
                      if (user?.globalRole == 'admin') ...[
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(Icons.verified_user_outlined, color: AppColors.secondary),
                          title: const Text('Activation des comptes'),
                          subtitle: const Text('Valider les inscriptions en attente'),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => context.push(AppRoutes.adminUsers),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: () async {
                    await ref.read(authStateProvider.notifier).logout();
                    if (context.mounted) {
                      context.go(AppRoutes.login);
                    }
                  },
                  icon: const Icon(Icons.logout_rounded),
                  label: Text(l10n.auth_logout),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.errorBackground,
                    foregroundColor: AppColors.error,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCreateOptions(context),
        backgroundColor: AppColors.secondary,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add_rounded, size: 28),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentNavIndex,
        onDestinationSelected: (index) {
          setState(() {
            _currentNavIndex = index;
            if (index == 2) {
              _unreadLiveNotifications = 0;
            }
          });
        },
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home_rounded),
            label: l10n.nav_home,
          ),
          NavigationDestination(
            icon: const Icon(Icons.groups_outlined),
            selectedIcon: const Icon(Icons.groups_rounded),
            label: l10n.nav_groups,
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: _unreadLiveNotifications > 0,
              label: Text('$_unreadLiveNotifications'),
              child: const Icon(Icons.notifications_none_rounded),
            ),
            selectedIcon: Badge(
              isLabelVisible: _unreadLiveNotifications > 0,
              label: Text('$_unreadLiveNotifications'),
              child: const Icon(Icons.notifications_rounded),
            ),
            label: l10n.nav_notifications,
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline_rounded),
            selectedIcon: const Icon(Icons.person_rounded),
            label: l10n.nav_profile,
          ),
        ],
      ),
    );
  }
}
