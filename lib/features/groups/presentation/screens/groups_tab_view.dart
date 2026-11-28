import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/repositories/groups_repository_impl.dart';
import '../../domain/entities/group_entity.dart';

class GroupsTabView extends ConsumerStatefulWidget {
  const GroupsTabView({super.key});

  @override
  ConsumerState<GroupsTabView> createState() => _GroupsTabViewState();
}

class _GroupsTabViewState extends ConsumerState<GroupsTabView> {
  List<GroupEntity> _groups = [];
  bool _isLoading = true;
  String? _errorMessage;
  String _selectedFilter = 'all'; // 'all' | 'my'

  @override
  void initState() {
    super.initState();
    _fetchGroups();
  }

  Future<void> _fetchGroups() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final repo = ref.read(groupsRepositoryProvider);
      final List<GroupEntity> list;
      if (_selectedFilter == 'my') {
        list = await repo.getMyGroups();
      } else {
        list = await repo.getGroups();
      }

      if (mounted) {
        setState(() {
          _groups = list;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Impossible de charger les groupes.';
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _toggleJoin(GroupEntity group) async {
    try {
      final repo = ref.read(groupsRepositoryProvider);
      if (group.isMember) {
        await repo.leaveGroup(group.id);
      } else {
        await repo.joinGroup(group.id);
      }
      _fetchGroups();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Action impossible sur ce groupe'), backgroundColor: AppColors.error),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      children: [
        // Filter bar
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
          color: AppColors.background,
          child: Row(
            children: [
              _FilterChip(
                label: l10n.common_all,
                isSelected: _selectedFilter == 'all',
                onSelected: () {
                  setState(() => _selectedFilter = 'all');
                  _fetchGroups();
                },
              ),
              const SizedBox(width: 8),
              _FilterChip(
                label: l10n.profile_myGroups,
                isSelected: _selectedFilter == 'my',
                onSelected: () {
                  setState(() => _selectedFilter = 'my');
                  _fetchGroups();
                },
              ),
            ],
          ),
        ),

        // List
        Expanded(
          child: RefreshIndicator(
            onRefresh: _fetchGroups,
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _errorMessage != null
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(_errorMessage!, style: const TextStyle(color: AppColors.textPrimary)),
                            const SizedBox(height: 12),
                            ElevatedButton(onPressed: _fetchGroups, child: Text(l10n.common_retry)),
                          ],
                        ),
                      )
                    : _groups.isEmpty
                        ? const Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.groups_outlined, size: 56, color: AppColors.primary),
                                SizedBox(height: 16),
                                Text('Aucun groupe disponible pour le moment.', style: TextStyle(color: AppColors.textSecondary)),
                              ],
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.all(16),
                            itemCount: _groups.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 12),
                            itemBuilder: (context, index) {
                              final group = _groups[index];
                              return Card(
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          CircleAvatar(
                                            backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                                            child: const Icon(Icons.groups_rounded, color: AppColors.primary),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  group.name,
                                                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                                                ),
                                                Text(
                                                  '${group.memberCount} membre(s) • ${group.isPublic ? "Public" : "Privé"}',
                                                  style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                                                ),
                                              ],
                                            ),
                                          ),
                                          ElevatedButton(
                                            onPressed: () => _toggleJoin(group),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: group.isMember ? AppColors.surfaceVariant : AppColors.primary,
                                              foregroundColor: group.isMember ? AppColors.textPrimary : Colors.white,
                                              minimumSize: const Size(80, 36),
                                            ),
                                            child: Text(group.isMember ? 'Quitter' : 'Rejoindre'),
                                          ),
                                        ],
                                      ),
                                      if (group.description != null && group.description!.isNotEmpty) ...[
                                        const SizedBox(height: 10),
                                        Text(
                                          group.description!,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                                        ),
                                      ],
                                    ],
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

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onSelected;

  const _FilterChip({required this.label, required this.isSelected, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onSelected,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? AppColors.primary : AppColors.border),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? Colors.white : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}
