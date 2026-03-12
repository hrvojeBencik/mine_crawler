// ignore_for_file: use_build_context_synchronously

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../../app/di.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../data/datasources/statistics_local_datasource.dart';

@RoutePage()
class StatisticsPage extends StatefulWidget {
  const StatisticsPage({super.key});

  @override
  State<StatisticsPage> createState() => _StatisticsPageState();
}

class _StatisticsPageState extends State<StatisticsPage> {
  @override
  Widget build(BuildContext context) {
    final stats = getIt<StatisticsLocalDataSource>().getStats();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Statistics'),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, size: 20),
            onPressed: () => _showResetDialog(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildStatRow(context, [
            _StatItem(
              'Runs Played',
              '${stats.totalRunsPlayed}',
              Icons.sports_esports,
            ),
            _StatItem(
              'Best Score',
              _formatNumber(stats.highestScore),
              Icons.emoji_events,
            ),
          ]),
          const SizedBox(height: 12),
          _buildStatRow(context, [
            _StatItem(
              'Total Score',
              _formatNumber(stats.totalScore),
              Icons.star,
            ),
            _StatItem(
              'Time Crawling',
              _formatDuration(stats.totalTimePlayed),
              Icons.timer,
            ),
          ]),
          const SizedBox(height: 12),
          _buildStatRow(context, [
            _StatItem(
              'Cells Revealed',
              _formatNumber(stats.totalCellsRevealed),
              Icons.grid_on,
            ),
            _StatItem(
              'Mines Hit',
              '${stats.totalMinesHit}',
              Icons.brightness_7,
            ),
          ]),
          const SizedBox(height: 12),
          _buildStatRow(context, [
            _StatItem(
              'Longest Streak',
              '${stats.longestStreak} cells',
              Icons.local_fire_department,
            ),
            _StatItem(
              'Deepest Zone',
              'Zone ${stats.deepestZoneReached}',
              Icons.explore,
            ),
          ]),
          const SizedBox(height: 12),
          _buildStatRow(context, [
            _StatItem(
              'Loot Collected',
              '${stats.totalLootCollected}',
              Icons.inventory_2,
            ),
            _StatItem(
              'Mines Absorbed',
              '${stats.shieldMinesAbsorbed}',
              Icons.shield,
            ),
          ]),
          const SizedBox(height: 12),
          _buildStatRow(context, [
            _StatItem(
              'Daily Streak',
              '${stats.dailyChallengeCurrentStreak} days',
              Icons.calendar_today,
            ),
            _StatItem(
              'Best Daily',
              _formatNumber(stats.dailyChallengeBestScore),
              Icons.leaderboard,
            ),
          ]),
        ],
      ),
    );
  }

  Widget _buildStatRow(BuildContext context, List<_StatItem> items) {
    return Row(
      children: items
          .map(
            (item) => Expanded(
              child: GlassCard(
                margin: EdgeInsets.only(
                  left: items.indexOf(item) == 0 ? 0 : 6,
                  right: items.indexOf(item) == items.length - 1 ? 0 : 6,
                ),
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(item.icon, size: 20, color: AppColors.primary),
                    const SizedBox(height: 8),
                    Text(
                      item.value,
                      style: context.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(item.label, style: context.textTheme.bodySmall),
                  ],
                ),
              ),
            ),
          )
          .toList(),
    );
  }

  String _formatNumber(int value) {
    if (value >= 1000000) return '${(value / 1000000).toStringAsFixed(1)}M';
    if (value >= 1000) return '${(value / 1000).toStringAsFixed(1)}K';
    return '$value';
  }

  String _formatDuration(int seconds) {
    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;
    if (hours > 0) return '${hours}h ${minutes}m';
    return '${minutes}m';
  }

  void _showResetDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset Statistics'),
        content: const Text(
          'This will permanently reset all statistics. Are you sure?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              await getIt<StatisticsLocalDataSource>().resetStats();
              if (ctx.mounted) Navigator.pop(ctx);
              if (mounted) {
                context.showSnack('Statistics reset');
                setState(() {});
              }
            },
            child: Text('Reset', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }
}

class _StatItem {
  final String label;
  final String value;
  final IconData icon;
  const _StatItem(this.label, this.value, this.icon);
}
