import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../domain/entities/achievement.dart';
import '../bloc/achievements_bloc.dart';
import '../bloc/achievements_event.dart';
import '../bloc/achievements_state.dart';

@RoutePage()
class AchievementsPage extends StatelessWidget {
  const AchievementsPage({super.key});

  static const _categoryDisplayNames = {
    AchievementCategory.progression: 'Progression',
    AchievementCategory.skill: 'Skill',
    AchievementCategory.collection: 'Collection',
    AchievementCategory.streak: 'Streak',
    AchievementCategory.exploration: 'Exploration',
    AchievementCategory.challenge: 'Challenge',
    AchievementCategory.hidden: 'Hidden',
  };

  @override
  Widget build(BuildContext context) {
    context.read<AchievementsBloc>().add(const LoadAchievements());
    final categories = AchievementCategory.values;

    return DefaultTabController(
      length: categories.length,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text('Achievements'),
          automaticallyImplyLeading: false,
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(48),
            child: BlocBuilder<AchievementsBloc, AchievementsState>(
              builder: (context, state) {
                return TabBar(
                  isScrollable: true,
                  tabAlignment: TabAlignment.start,
                  labelColor: AppColors.primary,
                  unselectedLabelColor: AppColors.textTertiary,
                  indicatorColor: AppColors.primary,
                  indicatorWeight: 2,
                  dividerColor: Colors.transparent,
                  tabs: categories.map((cat) {
                    final label = _categoryDisplayNames[cat] ?? cat.name;
                    final counts = state.maybeWhen(
                      loaded: (achievements) {
                        final items =
                            achievements.where((a) => a.category == cat);
                        final unlocked = items.where((a) => a.isUnlocked).length;
                        final total = items.length;
                        return '$unlocked/$total';
                      },
                      orElse: () => '',
                    );
                    return Tab(
                      text: counts.isNotEmpty ? '$label $counts' : label,
                    );
                  }).toList(),
                );
              },
            ),
          ),
        ),
        body: BlocBuilder<AchievementsBloc, AchievementsState>(
          builder: (context, state) {
            return state.maybeWhen(
              loaded: (achievements) => TabBarView(
                children: categories.map((cat) {
                  final items = achievements
                      .where((a) => a.category == cat)
                      .toList();
                  if (items.isEmpty) {
                    return Center(
                      child: Text(
                        'No achievements here yet. Keep exploring.',
                        style: context.textTheme.bodyMedium?.copyWith(
                          color: AppColors.textTertiary,
                        ),
                      ),
                    );
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: items.length,
                    itemBuilder: (context, index) =>
                        _AchievementCard(achievement: items[index]),
                  );
                }).toList(),
              ),
              error: (message) => Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text("Couldn't load achievements."),
                    const SizedBox(height: 8),
                    Text(
                      'Something went wrong. Tap to retry.',
                      style: context.textTheme.bodySmall,
                    ),
                    const SizedBox(height: 16),
                    TextButton(
                      onPressed: () => context
                          .read<AchievementsBloc>()
                          .add(const LoadAchievements()),
                      child: const Text('Try Again'),
                    ),
                  ],
                ),
              ),
              orElse: () => const Center(child: CircularProgressIndicator()),
            );
          },
        ),
      ),
    );
  }
}

class _AchievementCard extends StatelessWidget {
  final Achievement achievement;

  const _AchievementCard({required this.achievement});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      borderColor: achievement.isUnlocked
          ? AppColors.secondary.withAlpha(60)
          : null,
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: achievement.isUnlocked
                  ? AppColors.secondary.withAlpha(30)
                  : AppColors.surfaceLight,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              achievement.isUnlocked
                  ? Icons.emoji_events_rounded
                  : (achievement.category == AchievementCategory.hidden
                      ? Icons.help_outline_rounded
                      : Icons.lock_outline_rounded),
              color: achievement.isUnlocked
                  ? AppColors.secondary
                  : AppColors.textTertiary,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  achievement.title,
                  style: context.textTheme.titleSmall?.copyWith(
                    color: achievement.isUnlocked
                        ? AppColors.textPrimary
                        : AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  achievement.isUnlocked ||
                          achievement.category != AchievementCategory.hidden
                      ? achievement.description
                      : '???',
                  style: context.textTheme.bodySmall,
                ),
                if (!achievement.isUnlocked &&
                    achievement.targetValue > 1 &&
                    achievement.category != AchievementCategory.hidden) ...[
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: achievement.progressPercentage,
                      backgroundColor: AppColors.surfaceLight,
                      valueColor: const AlwaysStoppedAnimation(
                        AppColors.primary,
                      ),
                      minHeight: 4,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
