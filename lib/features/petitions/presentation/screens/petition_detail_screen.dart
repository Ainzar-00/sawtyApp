import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../auth/presentation/providers/auth_notifier.dart';
import '../../data/repositories/petitions_repository_impl.dart';
import '../providers/petitions_notifier.dart';
import '../widgets/petition_progress_bar.dart';

class PetitionDetailScreen extends ConsumerWidget {
  final String petitionId;

  const PetitionDetailScreen({
    super.key,
    required this.petitionId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final state = ref.watch(petitionDetailNotifierProvider(petitionId));
    final notifier =
        ref.read(petitionDetailNotifierProvider(petitionId).notifier);
    final currentUser = ref.watch(authStateProvider).user;

    final petition = state.petition;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          l10n.nav_petitions,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: l10n.common_pullToRefresh,
            onPressed: () => notifier.loadPetitionDetail(forceRefresh: true),
          ),
        ],
      ),
      body: Builder(
        builder: (context) {
          if (state.isLoading && petition == null) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.secondary),
            );
          }

          if (state.errorMessage != null && petition == null) {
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
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: () =>
                          notifier.loadPetitionDetail(forceRefresh: true),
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

          if (petition == null) {
            return const SizedBox.shrink();
          }

          final isOpen = petition.isOpenForSigning;

          return SingleChildScrollView(
            padding:
                const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Meta Card
                Container(
                  padding: const EdgeInsets.all(18.0),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Badges
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: isOpen
                                  ? AppColors.successBackground
                                  : AppColors.draftBackground,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 7,
                                  height: 7,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: isOpen
                                        ? AppColors.success
                                        : AppColors.draft,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  isOpen
                                      ? l10n.common_active
                                      : l10n.common_closed,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: isOpen
                                        ? AppColors.success
                                        : AppColors.draft,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: petition.isGroupPetition
                                  ? AppColors.primary.withValues(alpha: 0.08)
                                  : AppColors.secondary.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  petition.isGroupPetition
                                      ? Icons.group_outlined
                                      : Icons.public_rounded,
                                  size: 14,
                                  color: petition.isGroupPetition
                                      ? AppColors.primary
                                      : AppColors.secondary,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  petition.isGroupPetition
                                      ? l10n.nav_groups
                                      : 'Public',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: petition.isGroupPetition
                                        ? AppColors.primary
                                        : AppColors.secondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Spacer(),
                          const Icon(Icons.draw_outlined,
                              size: 16, color: AppColors.secondary),
                          const SizedBox(width: 4),
                          Text(
                            l10n.petition_totalSignatures(
                                petition.totalSignatures),
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Title
                      Text(
                        petition.title,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                          height: 1.3,
                        ),
                      ),

                      // Description
                      if (petition.description.trim().isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Text(
                          petition.description.trim(),
                          style: const TextStyle(
                            fontSize: 15,
                            color: AppColors.textSecondary,
                            height: 1.4,
                          ),
                        ),
                      ],

                      const SizedBox(height: 16),
                      const Divider(height: 1, color: AppColors.divider),
                      const SizedBox(height: 12),

                      // Date info (only if petition has an end date)
                      if (petition.hasEndDate)
                        Row(
                          children: [
                            const Icon(Icons.event_rounded,
                                size: 16, color: AppColors.textMuted),
                            const SizedBox(width: 6),
                            Builder(
                              builder: (context) {
                                final localEnd = petition.endAt!.toLocal();
                                return Text(
                                  'Date limite : ${localEnd.day.toString().padLeft(2, '0')}/${localEnd.month.toString().padLeft(2, '0')}/${localEnd.year} à ${localEnd.hour.toString().padLeft(2, '0')}:${localEnd.minute.toString().padLeft(2, '0')}',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppColors.textSecondary,
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      if (!petition.hasEndDate)
                        const Row(
                          children: [
                            Icon(Icons.all_inclusive_rounded,
                                size: 16, color: AppColors.textMuted),
                            SizedBox(width: 6),
                            Text(
                              'Pas de date limite',
                              style: TextStyle(
                                fontSize: 13,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Creator / Admin Management Card
                if (currentUser != null &&
                    (currentUser.id == petition.createdBy ||
                        currentUser.globalRole == 'admin')) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                          color: AppColors.secondary.withValues(alpha: 0.3)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.admin_panel_settings_outlined,
                                color: AppColors.secondary, size: 20),
                            const SizedBox(width: 8),
                            const Text(
                              'Gestion de la pétition',
                              style: TextStyle(
                                  fontWeight: FontWeight.w700, fontSize: 14),
                            ),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color:
                                    AppColors.secondary.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                petition.status.toUpperCase(),
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.secondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            if (petition.isDraft)
                              ElevatedButton.icon(
                                onPressed: () async {
                                  try {
                                    await ref
                                        .read(petitionsRepositoryProvider)
                                        .publishPetition(petition.id);
                                    ref
                                        .read(petitionsListNotifierProvider
                                            .notifier)
                                        .fetchPetitions(
                                            refresh: true, force: true);
                                    notifier.loadPetitionDetail(
                                        forceRefresh: true);
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                          backgroundColor: AppColors.success,
                                          content: Text(
                                              'Pétition publiée avec succès !'),
                                        ),
                                      );
                                    }
                                  } on AppException catch (e) {
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          backgroundColor: AppColors.error,
                                          content: Text(e.message),
                                        ),
                                      );
                                    }
                                  } catch (_) {
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                          backgroundColor: AppColors.error,
                                          content: Text(
                                              'Impossible de publier cette pétition.'),
                                        ),
                                      );
                                    }
                                  }
                                },
                                icon:
                                    const Icon(Icons.publish_rounded, size: 16),
                                label: Text(l10n.petition_publish),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.success,
                                  foregroundColor: Colors.white,
                                ),
                              ),
                            if (petition.isPublished)
                              OutlinedButton.icon(
                                onPressed: () async {
                                  final confirmed = await showDialog<bool>(
                                    context: context,
                                    builder: (ctx) => AlertDialog(
                                      title: Text(l10n.petition_close),
                                      content: const Text(
                                          'Êtes-vous sûr de vouloir clôturer cette pétition ?'),
                                      actions: [
                                        TextButton(
                                            onPressed: () =>
                                                Navigator.pop(ctx, false),
                                            child: Text(l10n.common_cancel)),
                                        ElevatedButton(
                                            onPressed: () =>
                                                Navigator.pop(ctx, true),
                                            child: Text(l10n.common_confirm)),
                                      ],
                                    ),
                                  );
                                  if (confirmed == true) {
                                    try {
                                      await ref
                                          .read(petitionsRepositoryProvider)
                                          .closePetition(petition.id);
                                      ref
                                          .read(petitionsListNotifierProvider
                                              .notifier)
                                          .fetchPetitions(
                                              refresh: true, force: true);
                                      notifier.loadPetitionDetail(
                                          forceRefresh: true);
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          const SnackBar(
                                            backgroundColor: AppColors.success,
                                            content: Text('Pétition clôturée.'),
                                          ),
                                        );
                                      }
                                    } on AppException catch (e) {
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          SnackBar(
                                            backgroundColor: AppColors.error,
                                            content: Text(e.message),
                                          ),
                                        );
                                      }
                                    } catch (_) {
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          const SnackBar(
                                            backgroundColor: AppColors.error,
                                            content: Text(
                                                'Impossible de clôturer cette pétition.'),
                                          ),
                                        );
                                      }
                                    }
                                  }
                                },
                                icon: const Icon(Icons.lock_outline_rounded,
                                    size: 16),
                                label: Text(l10n.petition_close),
                              ),
                            if (petition.isDraft)
                              IconButton(
                                icon: const Icon(Icons.delete_outline_rounded,
                                    color: AppColors.error),
                                tooltip: l10n.common_delete,
                                onPressed: () async {
                                  final confirmed = await showDialog<bool>(
                                    context: context,
                                    builder: (ctx) => AlertDialog(
                                      title: Text(l10n.common_delete),
                                      content: const Text(
                                          'Supprimer définitivement ce brouillon ?'),
                                      actions: [
                                        TextButton(
                                            onPressed: () =>
                                                Navigator.pop(ctx, false),
                                            child: Text(l10n.common_cancel)),
                                        ElevatedButton(
                                          style: ElevatedButton.styleFrom(
                                              backgroundColor: AppColors.error),
                                          onPressed: () =>
                                              Navigator.pop(ctx, true),
                                          child: Text(l10n.common_delete),
                                        ),
                                      ],
                                    ),
                                  );
                                  if (confirmed == true && context.mounted) {
                                    try {
                                      await ref
                                          .read(petitionsRepositoryProvider)
                                          .deletePetition(petition.id);
                                      ref
                                          .read(petitionsListNotifierProvider
                                              .notifier)
                                          .fetchPetitions(
                                              refresh: true, force: true);
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          const SnackBar(
                                            backgroundColor: AppColors.success,
                                            content:
                                                Text('Pétition supprimée.'),
                                          ),
                                        );
                                        context.pop(true);
                                      }
                                    } on AppException catch (e) {
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          SnackBar(
                                            backgroundColor: AppColors.error,
                                            content: Text(e.message),
                                          ),
                                        );
                                      }
                                    } catch (_) {
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          const SnackBar(
                                            backgroundColor: AppColors.error,
                                            content:
                                                Text('Suppression impossible.'),
                                          ),
                                        );
                                      }
                                    }
                                  }
                                },
                              ),
                          ],
                        ),
                        if (!petition.isDraft) ...[
                          const SizedBox(height: 8),
                          const Text(
                            'Note : Seuls les brouillons peuvent être supprimés. Une pétition publiée peut uniquement être clôturée.',
                            style: TextStyle(
                                fontSize: 12, color: AppColors.textMuted),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // Progress section
                if (petition.hasTarget) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18.0),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.track_changes_rounded,
                                color: AppColors.secondary, size: 20),
                            const SizedBox(width: 8),
                            Text(
                              l10n.petition_targetSignatures,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        PetitionProgressBar(petition: petition),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // Signing status banner
                if (state.hasSigned) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: AppColors.successBackground,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: AppColors.success.withValues(alpha: 0.3)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.check_circle_rounded,
                            color: AppColors.success, size: 22),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            l10n.petition_alreadySigned,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppColors.success,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ] else if (petition.isClosed || petition.isExpired) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: AppColors.draftBackground,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: AppColors.draft.withValues(alpha: 0.3)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.lock_clock_rounded,
                            color: AppColors.draft, size: 22),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            l10n.petition_closedNotice,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppColors.draft,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // Sign button (visible when user hasn't signed and petition is open)
                if (!state.hasSigned && isOpen) ...[
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton.icon(
                      onPressed: state.canSign
                          ? () async {
                              final success = await notifier.sign();
                              if (context.mounted) {
                                if (success) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(l10n.petition_signSuccess),
                                      backgroundColor: AppColors.success,
                                    ),
                                  );
                                } else if (state.errorMessage != null) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(state.errorMessage!),
                                      backgroundColor: AppColors.error,
                                    ),
                                  );
                                }
                              }
                            }
                          : null,
                      icon: state.isSigning
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.draw_rounded),
                      label: Text(
                        l10n.petition_sign,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.secondary,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: AppColors.disabled,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        elevation: 0,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // No-target signatures info
                if (!petition.hasTarget) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16.0),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.draw_outlined,
                            color: AppColors.secondary, size: 20),
                        const SizedBox(width: 10),
                        Text(
                          l10n.petition_totalSignatures(
                              petition.totalSignatures),
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                const SizedBox(height: 24),
              ],
            ),
          );
        },
      ),
    );
  }
}
