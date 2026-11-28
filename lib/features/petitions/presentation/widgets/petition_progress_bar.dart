import 'package:flutter/material.dart';
import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/petition_entity.dart';

class PetitionProgressBar extends StatelessWidget {
  final PetitionEntity petition;
  final bool compact;

  const PetitionProgressBar({
    super.key,
    required this.petition,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final progressFraction = petition.hasTarget
        ? (petition.totalSignatures / petition.targetSignatures).clamp(0.0, 1.0)
        : 0.0;
    final reached = petition.targetReached;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Progress bar
        Stack(
          children: [
            Container(
              height: compact ? 6 : 10,
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(compact ? 3 : 5),
              ),
            ),
            FractionallySizedBox(
              widthFactor: progressFraction,
              child: Container(
                height: compact ? 6 : 10,
                decoration: BoxDecoration(
                  color: reached ? AppColors.success : AppColors.secondary,
                  borderRadius: BorderRadius.circular(compact ? 3 : 5),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: compact ? 4 : 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            if (petition.hasTarget)
              Text(
                l10n.petition_progress(
                  petition.totalSignatures,
                  petition.targetSignatures,
                ),
                style: TextStyle(
                  fontSize: compact ? 12 : 13,
                  fontWeight: FontWeight.w600,
                  color: reached ? AppColors.success : AppColors.textSecondary,
                ),
              )
            else
              Text(
                l10n.petition_totalSignatures(petition.totalSignatures),
                style: TextStyle(
                  fontSize: compact ? 12 : 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
            if (petition.hasTarget)
              Text(
                '${petition.progressPercent.toStringAsFixed(0)}%',
                style: TextStyle(
                  fontSize: compact ? 12 : 14,
                  fontWeight: FontWeight.w700,
                  color: reached ? AppColors.success : AppColors.secondary,
                ),
              ),
          ],
        ),
      ],
    );
  }
}
