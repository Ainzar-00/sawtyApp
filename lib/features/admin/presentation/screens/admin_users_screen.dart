import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../data/api/admin_api.dart';

class AdminUsersScreen extends ConsumerStatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  ConsumerState<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends ConsumerState<AdminUsersScreen> {
  String _statusFilter = 'pending';
  List<UserEntity> _users = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final list = await ref.read(adminApiProvider).listUsers(
            status: _statusFilter == 'all' ? null : _statusFilter,
          );
      if (mounted) {
        setState(() {
          _users = list;
          _isLoading = false;
        });
      }
    } on AppException catch (e) {
      if (mounted) {
        setState(() {
          _error = e.message;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _error = 'Impossible de charger les utilisateurs.';
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _updateStatus(UserEntity user, String newStatus) async {
    try {
      await ref.read(adminApiProvider).setUserStatus(
            userId: user.id,
            status: newStatus,
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppColors.success,
            content: Text('${user.username} est maintenant "$newStatus".'),
          ),
        );
        _loadUsers();
      }
    } on AppException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(backgroundColor: AppColors.error, content: Text(e.message)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Activation des comptes',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            color: AppColors.surface,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _FilterChip(
                    label: 'En attente',
                    selected: _statusFilter == 'pending',
                    onTap: () {
                      setState(() => _statusFilter = 'pending');
                      _loadUsers();
                    },
                  ),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: 'Actifs',
                    selected: _statusFilter == 'active',
                    onTap: () {
                      setState(() => _statusFilter = 'active');
                      _loadUsers();
                    },
                  ),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: 'Suspendus',
                    selected: _statusFilter == 'suspended',
                    onTap: () {
                      setState(() => _statusFilter = 'suspended');
                      _loadUsers();
                    },
                  ),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: 'Tous',
                    selected: _statusFilter == 'all',
                    onTap: () {
                      setState(() => _statusFilter = 'all');
                      _loadUsers();
                    },
                  ),
                ],
              ),
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(_error!),
                            const SizedBox(height: 12),
                            ElevatedButton(
                              onPressed: _loadUsers,
                              child: const Text('Réessayer'),
                            ),
                          ],
                        ),
                      )
                    : _users.isEmpty
                        ? const Center(
                            child: Text(
                              'Aucun utilisateur dans cette catégorie.',
                              style: TextStyle(color: AppColors.textSecondary),
                            ),
                          )
                        : RefreshIndicator(
                            onRefresh: _loadUsers,
                            child: ListView.separated(
                              padding: const EdgeInsets.all(16),
                              itemCount: _users.length,
                              separatorBuilder: (_, __) => const SizedBox(height: 10),
                              itemBuilder: (context, index) {
                                final u = _users[index];
                                return Card(
                                  child: Padding(
                                    padding: const EdgeInsets.all(14),
                                    child: Row(
                                      children: [
                                        CircleAvatar(
                                          backgroundColor:
                                              AppColors.primary.withValues(alpha: 0.1),
                                          child: Text(
                                            u.firstName.isNotEmpty
                                                ? u.firstName[0].toUpperCase()
                                                : 'U',
                                            style: const TextStyle(
                                              color: AppColors.primary,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                u.fullName.isNotEmpty ? u.fullName : u.username,
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                              Text(
                                                '@${u.username} • ${u.email}',
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  color: AppColors.textSecondary,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        if (u.status != 'active')
                                          ElevatedButton(
                                            onPressed: () => _updateStatus(u, 'active'),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: AppColors.success,
                                              foregroundColor: Colors.white,
                                              minimumSize: const Size(80, 36),
                                            ),
                                            child: const Text('Activer'),
                                          )
                                        else if (u.globalRole != 'admin')
                                          OutlinedButton(
                                            onPressed: () => _updateStatus(u, 'suspended'),
                                            style: OutlinedButton.styleFrom(
                                              foregroundColor: AppColors.error,
                                              minimumSize: const Size(80, 36),
                                            ),
                                            child: const Text('Suspendre'),
                                          ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.background,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? Colors.white : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}
