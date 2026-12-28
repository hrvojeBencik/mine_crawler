import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../app/di.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../data/datasources/daily_quests_local_datasource.dart';
import '../../domain/entities/daily_quest.dart';

class DailyQuestsCard extends StatefulWidget {
  final VoidCallback? onCoinsChanged;

  const DailyQuestsCard({super.key, this.onCoinsChanged});

  @override
  State<DailyQuestsCard> createState() => _DailyQuestsCardState();
}

class _DailyQuestsCardState extends State<DailyQuestsCard> {
  final _questsSource = getIt<DailyQuestsLocalDataSource>();

  Future<void> _claimQuest(DailyQuest quest) async {
    final earned = await _questsSource.claimQuest(quest);
    if (earned > 0 && mounted) {
      HapticFeedback.mediumImpact();
      setState(() {});
      widget.onCoinsChanged?.call();
      AppToast.success(context, '+$earned coins claimed!');
    }
  }

  Future<void> _claimChest() async {
    final earned = await _questsSource.claimBonusChest();
    if (earned > 0 && mounted) {
      HapticFeedback.heavyImpact();
      setState(() {});
      widget.onCoinsChanged?.call();
      AppToast.success(context, 'Bonus Chest opened: +$earned coins!');
    }
  }

  @override
  Widget build(BuildContext context) {
    final quests = _questsSource.getTodayQuests();
    final completed = _questsSource.completedCount();
    final chestClaimed = _questsSource.isBonusChestClaimed();
    final canClaimChest = _questsSource.canClaimBonusChest();

    return GlassCard(
      borderColor: const Color(0xFFFFD700).withAlpha(45),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFD700).withAlpha(30),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.checklist_rounded,
                  color: Color(0xFFFFD700),
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Daily Quests',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: (completed >= 3
                          ? const Color(0xFF4CAF50)
                          : const Color(0xFFFFD700))
                      .withAlpha(30),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '$completed/3',
                  style: TextStyle(
                    color: completed >= 3
                        ? const Color(0xFF4CAF50)
                        : const Color(0xFFFFD700),
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (final q in quests) ...[
            _QuestRow(
              quest: q,
              progress: _questsSource.getProgress(q.id),
              claimed: _questsSource.isClaimed(q.id),
              onClaim: () => _claimQuest(q),
            ),
            const SizedBox(height: 10),
          ],
          // Bonus chest bar
          GestureDetector(
            onTap: canClaimChest ? _claimChest : null,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: canClaimChest
                    ? const Color(0xFFFFD700).withAlpha(35)
                    : Colors.white.withAlpha(10),
                border: Border.all(
                  color: canClaimChest
                      ? const Color(0xFFFFD700).withAlpha(140)
                      : Colors.white.withAlpha(18),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    chestClaimed
                        ? Icons.check_circle_rounded
                        : Icons.card_giftcard_rounded,
                    color: chestClaimed
                        ? const Color(0xFF4CAF50)
                        : (canClaimChest
                            ? const Color(0xFFFFD700)
                            : AppColors.textTertiary),
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      chestClaimed
                          ? 'Daily Bonus Chest Claimed!'
                          : (canClaimChest
                              ? 'Open Daily Bonus Chest!'
                              : 'Complete all 3 quests for Bonus Chest'),
                      style: TextStyle(
                        color: chestClaimed
                            ? const Color(0xFF4CAF50)
                            : (canClaimChest
                                ? const Color(0xFFFFD700)
                                : AppColors.textSecondary),
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (!chestClaimed)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.monetization_on_rounded,
                          size: 14,
                          color: Color(0xFFFFD700),
                        ),
                        const SizedBox(width: 3),
                        Text(
                          '+${DailyQuest.bonusChestReward}',
                          style: const TextStyle(
                            color: Color(0xFFFFD700),
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuestRow extends StatelessWidget {
  final DailyQuest quest;
  final int progress;
  final bool claimed;
  final VoidCallback onClaim;

  const _QuestRow({
    required this.quest,
    required this.progress,
    required this.claimed,
    required this.onClaim,
  });

  @override
  Widget build(BuildContext context) {
    final clamped = progress.clamp(0, quest.target);
    final isDone = clamped >= quest.target;
    final fraction = (clamped / quest.target).clamp(0.0, 1.0);

    return Row(
      children: [
        Icon(quest.icon, size: 18, color: quest.color),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      quest.title,
                      style: TextStyle(
                        color: claimed
                            ? AppColors.textTertiary
                            : AppColors.textPrimary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        decoration: claimed ? TextDecoration.lineThrough : null,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '$clamped/${quest.target}',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: LinearProgressIndicator(
                  value: fraction,
                  minHeight: 4,
                  backgroundColor: Colors.white.withAlpha(20),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    isDone ? const Color(0xFF4CAF50) : quest.color,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        if (claimed)
          const Icon(
            Icons.check_circle_rounded,
            size: 20,
            color: Color(0xFF4CAF50),
          )
        else if (isDone)
          GestureDetector(
            onTap: onClaim,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFF4CAF50),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '+${quest.rewardCoins}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          )
        else
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.monetization_on_rounded,
                size: 12,
                color: Color(0xFFFFD700),
              ),
              const SizedBox(width: 2),
              Text(
                '${quest.rewardCoins}',
                style: const TextStyle(
                  color: Color(0xFFFFD700),
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
      ],
    );
  }
}
