import 'package:flutter/material.dart';
import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/petition_entity.dart';
import 'petition_progress_bar.dart';

class PetitionCard extends StatelessWidget {
  final PetitionEntity petition;
  final VoidCallback onTap;

  const PetitionCard({
    super.key,
    required this.petition,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isOpen = petition.isOpenForSigning;
    final reached = petition.targetReached;

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.border, width: 1),
      ),
      color: AppColors.surface,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        splashColor: AppColors.splash,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Badges row
              Row(
                children: [
                  // Status badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: isOpen
                          ? (reached ? AppColors.successBackground : AppColors.successBackground)
                          : AppColors.draftBackground,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isOpen
                                ? (reached ? AppColors.success : AppColors.success)
                                : AppColors.draft,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          petition.isDraft
                              ? l10n.common_draft
                              : (isOpen
                                  ? (reached ? '✓ Objectif atteint' : l10n.common_active)
                                  : l10n.common_closed),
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

                  // Visibility badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: petition.isGroupPetition
                          ? AppColors.primary.withValues(alpha: 0.08)
                          : AppColors.secondary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          petition.isGroupPetition
                              ? Icons.group_outlined
                              : Icons.public_rounded,
                          size: 13,
                          color: petition.isGroupPetition
                              ? AppColors.primary
                              : AppColors.secondary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          petition.isGroupPetition ? l10n.nav_groups : 'Public',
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

                  // Signature icon
                  const Icon(Icons.draw_outlined, size: 16, color: AppColors.secondary),
                  const SizedBox(width: 4),
                  Text(
                    l10n.petition_totalSignatures(petition.totalSignatures),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Title
              Text(
                petition.title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                  height: 1.3,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),

              // Description
              if (petition.description.trim().isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  petition.description.trim(),
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                    height: 1.3,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],

              const SizedBox(height: 14),

              // Progress bar
              if (petition.hasTarget)
                PetitionProgressBar(petition: petition, compact: true),

              if (petition.hasTarget) const SizedBox(height: 8),

              // Footer
              const Row(
                children: [
                  Spacer(),
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 13,
                    color: AppColors.textMuted,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
