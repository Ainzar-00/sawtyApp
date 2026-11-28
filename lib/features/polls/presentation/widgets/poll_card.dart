import 'package:flutter/material.dart';
import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/poll_entity.dart';

class PollCard extends StatelessWidget {
  final PollEntity poll;
  final VoidCallback onTap;

  const PollCard({
    super.key,
    required this.poll,
    required this.onTap,
  });

  String _formatTimeRemaining(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (poll.isDraft) return l10n.common_draft;
    if (poll.isClosed) return l10n.common_closed;
    if (poll.isExpired) return l10n.poll_closedNotice;

    final remaining = poll.timeRemaining;
    if (remaining.inDays > 1) {
      return '${remaining.inDays} jours restants';
    } else if (remaining.inDays == 1) {
      return '1 jour restant';
    } else if (remaining.inHours > 1) {
      return '${remaining.inHours} heures restantes';
    } else if (remaining.inHours == 1) {
      return '1 heure restante';
    } else if (remaining.inMinutes > 0) {
      return '${remaining.inMinutes} minutes restantes';
    } else {
      return 'Expire bientôt';
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isOpen = poll.isOpenForVoting;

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
                          ? AppColors.successBackground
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
                            color: isOpen ? AppColors.success : AppColors.draft,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          poll.isDraft
                              ? l10n.common_draft
                              : (isOpen ? l10n.common_active : l10n.common_closed),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: isOpen ? AppColors.success : AppColors.draft,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),

                  // Visibility badge
                  if (poll.isGroupPoll)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.group_outlined, size: 13, color: AppColors.primary),
                          const SizedBox(width: 4),
                          Text(
                            l10n.nav_groups,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.secondary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.public_rounded, size: 13, color: AppColors.secondary),
                          SizedBox(width: 4),
                          Text(
                            'Public',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.secondary,
                            ),
                          ),
                        ],
                      ),
                    ),

                  const Spacer(),

                  // Time remaining
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.access_time_rounded,
                        size: 14,
                        color: isOpen ? AppColors.textSecondary : AppColors.textMuted,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _formatTimeRemaining(context),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: isOpen ? AppColors.textSecondary : AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Title
              Text(
                poll.title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                  height: 1.3,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),

              // Description if available
              if (poll.description != null && poll.description!.trim().isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  poll.description!.trim(),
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
              const Divider(height: 1, color: AppColors.divider),
              const SizedBox(height: 10),

              // Footer: Options count & Total votes
              Row(
                children: [
                  const Icon(Icons.list_alt_rounded, size: 16, color: AppColors.textMuted),
                  const SizedBox(width: 4),
                  Text(
                    '${poll.options.length} options',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(width: 16),
                  const Icon(Icons.how_to_vote_outlined, size: 16, color: AppColors.secondary),
                  const SizedBox(width: 4),
                  Text(
                    l10n.poll_totalVotes(poll.totalVotes),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const Spacer(),
                  const Icon(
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
