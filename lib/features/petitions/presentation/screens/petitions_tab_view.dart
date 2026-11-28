import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/navigation/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../providers/petitions_notifier.dart';
import '../widgets/petition_card.dart';
import '../widgets/petition_shimmer.dart';

class PetitionsTabView extends ConsumerStatefulWidget {
  const PetitionsTabView({super.key});

  @override
  ConsumerState<PetitionsTabView> createState() => _PetitionsTabViewState();
}

class _PetitionsTabViewState extends ConsumerState<PetitionsTabView>
    with AutomaticKeepAliveClientMixin {
  final ScrollController _scrollController = ScrollController();

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      ref.read(petitionsListNotifierProvider.notifier).fetchPetitions();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = AppLocalizations.of(context)!;
    final state = ref.watch(petitionsListNotifierProvider);
    final notifier = ref.read(petitionsListNotifierProvider.notifier);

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
                isSelected: state.selectedFilter == 'all',
                onSelected: () => notifier.setFilter('all'),
              ),
              const SizedBox(width: 8),
              _FilterChip(
                label: 'Publics',
                isSelected: state.selectedFilter == 'public',
                onSelected: () => notifier.setFilter('public'),
              ),
              const SizedBox(width: 8),
              _FilterChip(
                label: l10n.nav_groups,
                isSelected: state.selectedFilter == 'groups',
                onSelected: () => notifier.setFilter('groups'),
              ),
            ],
          ),
        ),

        // Content
        Expanded(
          child: Builder(
            builder: (context) {
              if (state.isLoading) {
                return const PetitionShimmer();
              }

              if (state.errorMessage != null && state.petitions.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: const BoxDecoration(
                            color: AppColors.errorBackground,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.error_outline_rounded,
                            size: 48,
                            color: AppColors.error,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          state.errorMessage!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 15,
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 18),
                        ElevatedButton.icon(
                          onPressed: () => notifier.fetchPetitions(refresh: true, force: true),
                          icon: const Icon(Icons.refresh_rounded),
                          label: Text(l10n.common_retry),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }

              if (state.petitions.isEmpty) {
                return RefreshIndicator(
                  color: AppColors.secondary,
                  onRefresh: () => notifier.fetchPetitions(refresh: true),
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      SizedBox(height: MediaQuery.of(context).size.height * 0.15),
                      Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: AppColors.secondary.withValues(alpha: 0.08),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.history_edu_outlined,
                                size: 56,
                                color: AppColors.secondary,
                              ),
                            ),
                            const SizedBox(height: 18),
                            Text(
                              l10n.petition_empty,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 40.0),
                              child: Text(
                                'Les pétitions citoyennes en cours apparaîtront ici. Tirez vers le bas pour actualiser.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: AppColors.textSecondary,
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }

              return RefreshIndicator(
                color: AppColors.secondary,
                onRefresh: () => notifier.fetchPetitions(refresh: true, force: true),
                child: ListView.separated(
                  controller: _scrollController,
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  physics: const AlwaysScrollableScrollPhysics(),
                  itemCount: state.petitions.length + (state.hasMore ? 1 : 0),
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    if (index >= state.petitions.length) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: Center(
                          child: SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        ),
                      );
                    }
                    final petition = state.petitions[index];
                    return PetitionCard(
                      petition: petition,
                      onTap: () {
                        context.push(AppRoutes.petitionDetail(petition.id));
                      },
                    );
                  },
                ),
              );
            },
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

  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onSelected,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.secondary : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColors.secondary : AppColors.border,
          ),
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
