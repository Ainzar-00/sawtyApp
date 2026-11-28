import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../auth/presentation/providers/auth_notifier.dart';
import '../../data/repositories/groups_repository_impl.dart';
import '../../domain/entities/group_entity.dart';

class TargetGroupsSelector extends ConsumerStatefulWidget {
  final Set<String> selectedGroupIds;
  final bool includeSubgroups;
  final ValueChanged<Set<String>> onSelectionChanged;
  final ValueChanged<bool> onIncludeSubgroupsChanged;

  const TargetGroupsSelector({
    super.key,
    required this.selectedGroupIds,
    required this.includeSubgroups,
    required this.onSelectionChanged,
    required this.onIncludeSubgroupsChanged,
  });

  @override
  ConsumerState<TargetGroupsSelector> createState() =>
      _TargetGroupsSelectorState();
}

class _TargetGroupsSelectorState extends ConsumerState<TargetGroupsSelector> {
  List<GroupEntity> _eligibleGroups = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadEligibleGroups();
  }

  Future<void> _loadEligibleGroups() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final repo = ref.read(groupsRepositoryProvider);
      final user = ref.read(authStateProvider).user;
      final isPlatformAdmin = user?.globalRole == 'admin';

      final List<GroupEntity> groups;
      if (isPlatformAdmin) {
        groups = await repo.getGroups(limit: 100);
      } else {
        final myGroups = await repo.getMyGroups();
        groups = myGroups.where((g) {
          final role = g.userRole;
          return g.isMember &&
              (role == 'owner' || role == 'admin' || role == 'moderator');
        }).toList();
      }

      if (mounted) {
        setState(() {
          _eligibleGroups = groups.where((g) => g.status == 'active').toList();
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _error = 'Impossible de charger vos groupes éligibles.';
          _isLoading = false;
        });
      }
    }
  }

  void _toggleGroup(String groupId) {
    final next = Set<String>.from(widget.selectedGroupIds);
    if (next.contains(groupId)) {
      next.remove(groupId);
    } else {
      next.add(groupId);
    }
    widget.onSelectionChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.groups_rounded, size: 18, color: AppColors.primary),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Groupes cibles *',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                ),
              ),
              if (!_isLoading)
                IconButton(
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  tooltip: 'Actualiser les groupes',
                  onPressed: _loadEligibleGroups,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
            ],
          ),
          const SizedBox(height: 8),
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Center(
                child: SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            )
          else if (_error != null)
            Row(
              children: [
                Expanded(
                  child: Text(
                    _error!,
                    style: const TextStyle(color: AppColors.error, fontSize: 13),
                  ),
                ),
                TextButton(
                  onPressed: _loadEligibleGroups,
                  child: const Text('Réessayer'),
                ),
              ],
            )
          else if (_eligibleGroups.isEmpty)
            const Text(
              'Aucun groupe gérable trouvé. Vous devez être propriétaire, administrateur ou modérateur d\'un groupe actif pour le cibler.',
              style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
            )
          else ...[
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _eligibleGroups.map((group) {
                final isSelected = widget.selectedGroupIds.contains(group.id);
                return FilterChip(
                  selected: isSelected,
                  label: Text(
                    group.userRole != null
                        ? '${group.name} (${group.userRole})'
                        : group.name,
                  ),
                  selectedColor: AppColors.primary.withValues(alpha: 0.16),
                  checkmarkColor: AppColors.primary,
                  labelStyle: TextStyle(
                    fontSize: 13,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected ? AppColors.primary : AppColors.textPrimary,
                  ),
                  onSelected: (_) => _toggleGroup(group.id),
                );
              }).toList(),
            ),
            const SizedBox(height: 10),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              dense: true,
              title: const Text(
                'Inclure les sous-groupes',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
              subtitle: const Text(
                'Étendre l\'accès aux sous-groupes rattachés',
                style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
              ),
              value: widget.includeSubgroups,
              onChanged: widget.onIncludeSubgroupsChanged,
            ),
          ],
        ],
      ),
    );
  }
}
