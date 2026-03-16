import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../../app/di.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/services/notification_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../achievements/data/datasources/achievements_local_datasource.dart';
import '../../../achievements/presentation/bloc/achievements_bloc.dart';
import '../../../achievements/presentation/bloc/achievements_event.dart';
import '../../../game/data/datasources/game_save_datasource.dart';
import '../../../skins/data/datasources/skins_local_datasource.dart';
import '../../../skins/domain/entities/cell_skin.dart';
import '../../../statistics/data/datasources/statistics_local_datasource.dart';
import '../../../streak_rewards/data/datasources/streak_rewards_local_datasource.dart';
import '../../../streak_rewards/domain/entities/streak_reward.dart';
import '../../../subscription/presentation/bloc/subscription_bloc.dart';
import '../../../subscription/presentation/bloc/subscription_event.dart';
import '../../../subscription/presentation/bloc/subscription_state.dart';

@RoutePage()
class DevOptionsPage extends StatefulWidget {
  const DevOptionsPage({super.key});

  @override
  State<DevOptionsPage> createState() => _DevOptionsPageState();
}

class _DevOptionsPageState extends State<DevOptionsPage>
    with SingleTickerProviderStateMixin {
  final _skinsDatasource = getIt<SkinsLocalDataSource>();
  final _achievementsDatasource = getIt<AchievementsLocalDataSource>();
  final _statsDatasource = getIt<StatisticsLocalDataSource>();
  final _streakDatasource = getIt<StreakRewardsLocalDataSource>();
  final _gameSaveDatasource = getIt<GameSaveDataSource>();

  Box get _settingsBox => Hive.box(AppConstants.hiveSettingsBox);

  late final AnimationController _headerPulse;
  int _tapCount = 0;
  final List<String> _logEntries = [];

  @override
  void initState() {
    super.initState();
    _headerPulse = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _headerPulse.dispose();
    super.dispose();
  }

  void _log(String message) {
    setState(() {
      _logEntries.insert(0, '[${TimeOfDay.now().format(context)}] $message');
      if (_logEntries.length > 50) _logEntries.removeLast();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: GestureDetector(
          onTap: () {
            _tapCount++;
            if (_tapCount >= 7) {
              _tapCount = 0;
              _showEasterEgg();
            }
          },
          child: const Text('Developer Options'),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.router.maybePop(),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          _buildHeader(),

          const SizedBox(height: 8),

          _buildSectionHeader('QUICK ACTIONS'),
          _buildQuickActions(),

          const Divider(height: 32),

          _buildSectionHeader('CELL SKINS'),
          _buildSkinControls(),

          const Divider(height: 32),

          _buildSectionHeader('ACHIEVEMENTS'),
          _buildAchievementControls(),

          const Divider(height: 32),

          _buildSectionHeader('STREAK REWARDS'),
          _buildStreakControls(),

          const Divider(height: 32),

          _buildSectionHeader('NOTIFICATIONS'),
          _buildNotificationControls(),

          const Divider(height: 32),

          _buildSectionHeader('DAILY CHALLENGE'),
          _buildDailyChallengeControls(),

          const Divider(height: 32),

          _buildSectionHeader('STATISTICS'),
          _buildStatsControls(),

          const Divider(height: 32),

          _buildSectionHeader('SUBSCRIPTION'),
          _buildSubscriptionControls(),

          const Divider(height: 32),

          _buildSectionHeader('GAME SAVE'),
          _buildGameSaveControls(),

          const Divider(height: 32),

          _buildSectionHeader('NUCLEAR OPTIONS'),
          _buildNuclearOptions(),

          if (_logEntries.isNotEmpty) ...[
            const Divider(height: 32),
            _buildSectionHeader('CONSOLE LOG'),
            _buildConsoleLog(),
          ],
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return AnimatedBuilder(
      animation: _headerPulse,
      builder: (context, child) {
        final glowOpacity = 0.1 + (_headerPulse.value * 0.15);
        return Container(
          margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.warning.withAlpha((glowOpacity * 255).round()),
                AppColors.error.withAlpha((glowOpacity * 0.5 * 255).round()),
              ],
            ),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.warning.withAlpha(60)),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.bug_report_rounded,
                color: AppColors.warning,
                size: 28,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Debug Mode Active',
                      style: context.textTheme.titleSmall?.copyWith(
                        color: AppColors.warning,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'These options are only available in debug builds',
                      style: context.textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Text(
        title,
        style: context.textTheme.labelMedium?.copyWith(
          letterSpacing: 1.5,
          color: AppColors.textTertiary,
        ),
      ),
    );
  }

  // ── Quick Actions ──────────────────────────────────────────────────────

  Widget _buildQuickActions() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          _actionChip(
            label: 'Unlock Everything',
            icon: Icons.lock_open_rounded,
            color: AppColors.secondary,
            onTap: _unlockEverything,
          ),
          _actionChip(
            label: 'Lock Everything',
            icon: Icons.lock_rounded,
            color: AppColors.error,
            onTap: _lockEverything,
          ),
          _actionChip(
            label: 'Factory Reset',
            icon: Icons.restart_alt_rounded,
            color: AppColors.error,
            onTap: () => _confirmAction(
              'Factory Reset',
              'This will reset ALL data to initial state. Are you sure?',
              _factoryReset,
            ),
          ),
        ],
      ),
    );
  }

  Widget _actionChip({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: color.withAlpha(20),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 6),
              Text(
                label,
                style: context.textTheme.labelMedium?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Skins ──────────────────────────────────────────────────────────────

  Widget _buildSkinControls() {
    final unlocked = _skinsDatasource.getUnlockedSkins();
    final activeSkin = _skinsDatasource.getActiveSkin();

    return Column(
      children: [
        ListTile(
          leading: const Icon(
            Icons.palette_rounded,
            color: AppColors.primaryLight,
          ),
          title: Text(
            '${unlocked.length}/${CellSkinId.values.length} unlocked',
          ),
          subtitle: Text('Active: ${activeSkin.name}'),
          trailing: TextButton(
            onPressed: () async {
              for (final skin in CellSkinId.values) {
                await _skinsDatasource.unlockSkin(skin);
              }
              _log('Unlocked all ${CellSkinId.values.length} skins');
              setState(() {});
            },
            child: const Text('Unlock All'),
          ),
        ),
        ...CellSkinId.values.where((s) => s != CellSkinId.classic).map((skin) {
          final isUnlocked = unlocked.contains(skin);
          return _buildToggleTile(
            title: CellSkin.fromId(skin).name,
            subtitle:
                '${CellSkin.fromId(skin).tierLabel} · ${CellSkin.fromId(skin).price} coins',
            value: isUnlocked,
            color: CellSkin.fromId(skin).unrevealedColor,
            onChanged: (v) async {
              if (v) {
                //""
                await _skinsDatasource.unlockSkin(skin);
                _log('Unlocked skin: ${skin.name}');
              } else {
                final current = _skinsDatasource.getUnlockedSkins();
                current.remove(skin);
                await _setUnlockedSkins(current);
                _log('Locked skin: ${skin.name}');
              }
              setState(() {});
            },
          );
        }),
      ],
    );
  }

  Future<void> _setUnlockedSkins(Set<CellSkinId> skins) async {
    skins.add(CellSkinId.classic);
    await _settingsBox.put('unlocked_skins', skins.map((s) => s.name).toList());
    final active = _skinsDatasource.getActiveSkin();
    if (!skins.contains(active)) {
      await _skinsDatasource.setActiveSkin(CellSkinId.classic);
    }
  }

  // ── Achievements ───────────────────────────────────────────────────────

  Widget _buildAchievementControls() {
    final achievements = _achievementsDatasource.getAchievements();
    final unlockedCount = achievements.where((a) => a.isUnlocked).length;

    return Column(
      children: [
        ListTile(
          leading: const Icon(
            Icons.emoji_events_rounded,
            color: AppColors.secondary,
          ),
          title: Text('$unlockedCount/${achievements.length} unlocked'),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextButton(
                onPressed: () async {
                  for (final a in achievements) {
                    await _achievementsDatasource.unlockAchievement(a.id);
                  }
                  _refreshAchievementsBloc();
                  _log('Unlocked all ${achievements.length} achievements');
                  setState(() {});
                },
                child: const Text('Unlock All'),
              ),
              TextButton(
                onPressed: () async {
                  await _settingsBox.delete('achievements_progress');
                  _refreshAchievementsBloc();
                  _log('Reset all achievements');
                  setState(() {});
                },
                child: const Text(
                  'Reset',
                  style: TextStyle(color: AppColors.error),
                ),
              ),
            ],
          ),
        ),
        ...achievements.map(
          (a) => _buildToggleTile(
            title: a.title,
            subtitle:
                '${a.progress.toInt()}/${a.targetValue.toInt()} — ${a.description}',
            value: a.isUnlocked,
            color: a.isUnlocked ? AppColors.secondary : AppColors.textTertiary,
            onChanged: (v) async {
              if (v) {
                await _achievementsDatasource.unlockAchievement(a.id);
                _log('Unlocked: ${a.title}');
              } else {
                await _achievementsDatasource.updateProgress(a.id, 0);
                _log('Reset: ${a.title}');
              }
              _refreshAchievementsBloc();
              setState(() {});
            },
          ),
        ),
      ],
    );
  }

  // ── Streak Rewards ─────────────────────────────────────────────────────

  Widget _buildStreakControls() {
    final claimed = _streakDatasource.getClaimedRewards();

    return Column(
      children: [
        ListTile(
          leading: const Icon(
            Icons.local_fire_department_rounded,
            color: AppColors.warning,
          ),
          title: Text('${claimed.length}/${StreakReward.all.length} claimed'),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextButton(
                onPressed: () async {
                  for (final r in StreakReward.all) {
                    await _streakDatasource.claimReward(r.requiredDays);
                  }
                  _log('Claimed all streak rewards');
                  setState(() {});
                },
                child: const Text('Claim All'),
              ),
              TextButton(
                onPressed: () async {
                  await _settingsBox.delete('claimed_streak_rewards');
                  _log('Reset all streak rewards');
                  setState(() {});
                },
                child: const Text(
                  'Reset',
                  style: TextStyle(color: AppColors.error),
                ),
              ),
            ],
          ),
        ),
        ...StreakReward.all.map(
          (r) => _buildToggleTile(
            title: '${r.requiredDays}-day: ${r.title}',
            subtitle: r.description,
            value: claimed.contains(r.requiredDays),
            color: r.color,
            onChanged: (v) async {
              if (v) {
                await _streakDatasource.claimReward(r.requiredDays);
                _log('Claimed ${r.requiredDays}-day reward');
              } else {
                final current = _streakDatasource.getClaimedRewards();
                current.remove(r.requiredDays);
                await _settingsBox.put(
                  'claimed_streak_rewards',
                  current.toList(),
                );
                _log('Unclaimed ${r.requiredDays}-day reward');
              }
              setState(() {});
            },
          ),
        ),
      ],
    );
  }

  // ── Notifications ─────────────────────────────────────────────────────

  Widget _buildNotificationControls() {
    final notifService = getIt<NotificationService>();

    return Column(
      children: [
        ListTile(
          leading: Icon(
            notifService.isEnabled
                ? Icons.notifications_active_rounded
                : Icons.notifications_off_rounded,
            color: notifService.isEnabled
                ? AppColors.warning
                : AppColors.textTertiary,
          ),
          title: Text(
            notifService.isEnabled
                ? 'Reminders ON (${notifService.reminderHour.toString().padLeft(2, '0')}:${notifService.reminderMinute.toString().padLeft(2, '0')})'
                : 'Reminders OFF',
          ),
          subtitle: Text(
            'Prompt shown: ${notifService.hasShownPrompt}',
          ),
        ),
        _devButton(
          icon: Icons.notifications_rounded,
          label: 'Send Test Notification (10s)',
          subtitle: 'Fires a daily reminder notification in 10 seconds',
          color: AppColors.warning,
          onTap: () async {
            final granted = await notifService.requestPermission();
            if (!granted) {
              _log('Notification permission denied');
              if (mounted) {
                context.showSnack('Notification permission denied');
              }
              return;
            }
            await notifService.scheduleTestNotification();
            _log('Test notification scheduled in 10 seconds');
            if (mounted) {
              context.showSnack('Test notification in 10 seconds!');
            }
          },
        ),
        _devButton(
          icon: Icons.restart_alt_rounded,
          label: 'Reset Notification Prompt',
          subtitle: 'Clear the "prompt shown" flag so it shows again',
          color: AppColors.warning,
          onTap: () async {
            await _settingsBox.delete('notification_prompt_shown');
            _log('Reset notification prompt flag');
            setState(() {});
          },
        ),
      ],
    );
  }

  // ── Daily Challenge ───────────────────────────────────────────────────

  static const _infiniteDailyKey = 'dev_infinite_daily';

  Widget _buildDailyChallengeControls() {
    final infiniteEnabled =
        _settingsBox.get(_infiniteDailyKey, defaultValue: false) as bool;

    return Column(
      children: [
        SwitchListTile(
          secondary: Icon(
            Icons.all_inclusive_rounded,
            color: infiniteEnabled ? AppColors.warning : AppColors.textTertiary,
          ),
          title: const Text('Infinite Daily Challenges'),
          subtitle: const Text(
            'Play unlimited challenges to test balance. '
            'Each completion picks a new random challenge.',
          ),
          value: infiniteEnabled,
          activeThumbColor: AppColors.warning,
          onChanged: (v) {
            _settingsBox.put(_infiniteDailyKey, v);
            _log(
              v
                  ? 'Enabled infinite daily challenges'
                  : 'Disabled infinite daily challenges',
            );
            setState(() {});
          },
        ),
        _devButton(
          icon: Icons.restart_alt_rounded,
          label: 'Reset Today\'s Challenge',
          subtitle: 'Clear attempted/completed flags for today',
          color: AppColors.warning,
          onTap: () async {
            final now = DateTime.now();
            final key =
                '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
            await _settingsBox.delete('daily_attempted_$key');
            await _settingsBox.delete('daily_completed_$key');
            await _settingsBox.delete('daily_best_$key');
            _log('Reset today\'s daily challenge ($key)');
            setState(() {});
          },
        ),
      ],
    );
  }

  // ── Statistics ─────────────────────────────────────────────────────────

  Widget _buildStatsControls() {
    final stats = _statsDatasource.getStats();

    return Column(
      children: [
        ListTile(
          leading: const Icon(
            Icons.bar_chart_rounded,
            color: AppColors.primaryLight,
          ),
          title: Text('${stats.totalRunsPlayed} runs played'),
          subtitle: Text(
            'High: ${stats.highestScore} / Zone: ${stats.deepestZoneReached} / '
            'Cells: ${stats.totalCellsRevealed}',
          ),
        ),
        _devButton(
          icon: Icons.auto_graph_rounded,
          label: 'Inject Veteran Stats',
          subtitle: 'Simulate 100+ hours of gameplay',
          onTap: () async {
            final stats = _statsDatasource.getStats();
            await _statsDatasource.saveStats(
              stats.copyWith(
                totalRunsPlayed: 247,
                totalScore: 1850430,
                highestScore: 42750,
                totalCellsRevealed: 28340,
                totalMinesHit: 612,
                totalFlagsPlaced: 3480,
                correctFlags: 2810,
                longestStreak: 63,
                deepestZoneReached: 5,
                totalLootCollected: 892,
                totalTimePlayed: 387600,
                runsReachingZone2: 189,
                runsReachingZone3: 97,
                runsReachingZone4: 34,
                runsReachingZone5: 8,
                dailyChallengesCompleted: 52,
                dailyChallengeCurrentStreak: 14,
                dailyChallengeBestStreak: 31,
                dailyChallengeBestScore: 38200,
              ),
            );
            _log('Injected veteran stats (247 runs, 107h played)');
            setState(() {});
          },
        ),
        _devButton(
          icon: Icons.child_care_rounded,
          label: 'Inject Newbie Stats',
          subtitle: 'Simulate a fresh player with a few runs',
          onTap: () async {
            await _statsDatasource.saveStats(
              _statsDatasource.getStats().copyWith(
                totalRunsPlayed: 5,
                totalScore: 2340,
                highestScore: 820,
                totalCellsRevealed: 187,
                totalMinesHit: 14,
                totalFlagsPlaced: 23,
                correctFlags: 11,
                longestStreak: 8,
                deepestZoneReached: 1,
                totalLootCollected: 7,
                totalTimePlayed: 1800,
              ),
            );
            _log('Injected newbie stats (5 runs, 30min played)');
            setState(() {});
          },
        ),
        _devButton(
          icon: Icons.delete_sweep_rounded,
          label: 'Reset Statistics',
          subtitle: 'Clear all stats to zero',
          color: AppColors.error,
          onTap: () async {
            await _statsDatasource.resetStats();
            _log('Reset all statistics');
            setState(() {});
          },
        ),
      ],
    );
  }

  // ── Subscription ───────────────────────────────────────────────────────

  Widget _buildSubscriptionControls() {
    return BlocBuilder<SubscriptionBloc, SubscriptionState>(
      builder: (context, state) {
        final isPremium = state.maybeWhen(
          loaded: (status, _) => status.isPremium,
          orElse: () => false,
        );

        return SwitchListTile(
          secondary: Icon(
            isPremium ? Icons.diamond_rounded : Icons.diamond_outlined,
            color: isPremium ? AppColors.secondary : AppColors.textTertiary,
          ),
          title: Text(isPremium ? 'Premium Active' : 'Free Tier'),
          subtitle: const Text('Toggle premium subscription override'),
          value: isPremium,
          onChanged: (v) {
            context.read<SubscriptionBloc>().add(DevOverrideSubscription(v));
            _log(v ? 'Enabled premium override' : 'Disabled premium override');
          },
        );
      },
    );
  }

  // ── Game Save ──────────────────────────────────────────────────────────

  Widget _buildGameSaveControls() {
    final hasSave = _gameSaveDatasource.hasSavedGame();

    return Column(
      children: [
        ListTile(
          leading: Icon(
            hasSave ? Icons.save_rounded : Icons.save_outlined,
            color: hasSave ? AppColors.primary : AppColors.textTertiary,
          ),
          title: Text(hasSave ? 'Saved game found' : 'No saved game'),
        ),
        if (hasSave)
          _devButton(
            icon: Icons.delete_forever_rounded,
            label: 'Delete Saved Game',
            subtitle: 'Remove current save data',
            color: AppColors.error,
            onTap: () async {
              await _gameSaveDatasource.deleteSave();
              _log('Deleted saved game');
              setState(() {});
            },
          ),
      ],
    );
  }

  // ── Nuclear Options ────────────────────────────────────────────────────

  Widget _buildNuclearOptions() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.error.withAlpha(60)),
          borderRadius: BorderRadius.circular(12),
          color: AppColors.error.withAlpha(10),
        ),
        child: Column(
          children: [
            _devButton(
              icon: Icons.whatshot_rounded,
              label: 'Unlock Everything',
              subtitle: 'All skins, achievements, streak rewards + premium',
              color: AppColors.secondary,
              onTap: _unlockEverything,
            ),
            const Divider(height: 1, indent: 16, endIndent: 16),
            _devButton(
              icon: Icons.lock_rounded,
              label: 'Lock Everything',
              subtitle: 'Reset all unlocks, keep stats',
              color: AppColors.warning,
              onTap: _lockEverything,
            ),
            const Divider(height: 1, indent: 16, endIndent: 16),
            _devButton(
              icon: Icons.local_fire_department_rounded,
              label: 'Factory Reset',
              subtitle: 'Wipe ALL data. Like a fresh install.',
              color: AppColors.error,
              onTap: () => _confirmAction(
                'Factory Reset',
                'This will erase ALL data — stats, unlocks, saves, everything. '
                    'This cannot be undone.\n\nProceed?',
                _factoryReset,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Console Log ────────────────────────────────────────────────────────

  Widget _buildConsoleLog() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.black87,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.primary.withAlpha(40)),
      ),
      constraints: const BoxConstraints(maxHeight: 200),
      child: ListView.builder(
        reverse: false,
        itemCount: _logEntries.length,
        itemBuilder: (context, index) {
          return Text(
            _logEntries[index],
            style: const TextStyle(
              fontFamily: 'monospace',
              fontSize: 11,
              color: AppColors.primary,
              height: 1.5,
            ),
          );
        },
      ),
    );
  }

  // ── Shared Widgets ─────────────────────────────────────────────────────

  Widget _buildToggleTile({
    required String title,
    required String subtitle,
    required bool value,
    required Color color,
    required ValueChanged<bool> onChanged,
  }) {
    return SwitchListTile(
      dense: true,
      title: Text(
        title,
        style: context.textTheme.bodyMedium?.copyWith(
          color: value ? AppColors.textPrimary : AppColors.textSecondary,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: context.textTheme.bodySmall?.copyWith(
          color: AppColors.textTertiary,
          fontSize: 11,
        ),
      ),
      value: value,
      activeThumbColor: color,
      onChanged: onChanged,
    );
  }

  Widget _devButton({
    required IconData icon,
    required String label,
    String? subtitle,
    Color color = AppColors.primary,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(label),
      subtitle: subtitle != null
          ? Text(
              subtitle,
              style: context.textTheme.bodySmall?.copyWith(
                color: AppColors.textTertiary,
              ),
            )
          : null,
      trailing: Icon(Icons.chevron_right_rounded, color: color.withAlpha(100)),
      onTap: onTap,
    );
  }

  // ── Actions ────────────────────────────────────────────────────────────

  Future<void> _unlockEverything() async {
    for (final skin in CellSkinId.values) {
      await _skinsDatasource.unlockSkin(skin);
    }
    for (final a in _achievementsDatasource.getAchievements()) {
      await _achievementsDatasource.unlockAchievement(a.id);
    }
    _refreshAchievementsBloc();
    for (final r in StreakReward.all) {
      await _streakDatasource.claimReward(r.requiredDays);
    }
    if (mounted) {
      context.read<SubscriptionBloc>().add(const DevOverrideSubscription(true));
    }

    _log('Unlocked EVERYTHING (skins, achievements, rewards, premium)');
    setState(() {});
  }

  Future<void> _lockEverything() async {
    await _setUnlockedSkins({CellSkinId.classic});
    await _skinsDatasource.setActiveSkin(CellSkinId.classic);

    await _settingsBox.delete('achievements_progress');
    _refreshAchievementsBloc();

    await _settingsBox.delete('claimed_streak_rewards');

    if (mounted) {
      context.read<SubscriptionBloc>().add(
        const DevOverrideSubscription(false),
      );
    }

    _log('Locked everything back to defaults');
    setState(() {});
  }

  Future<void> _factoryReset() async {
    await _setUnlockedSkins({CellSkinId.classic});
    await _skinsDatasource.setActiveSkin(CellSkinId.classic);
    await _settingsBox.delete('achievements_progress');
    await _settingsBox.delete('claimed_streak_rewards');
    await _statsDatasource.resetStats();
    await _gameSaveDatasource.deleteSave();

    _refreshAchievementsBloc();

    if (mounted) {
      context.read<SubscriptionBloc>().add(
        const DevOverrideSubscription(false),
      );
    }

    _log('FACTORY RESET — all data wiped');
    setState(() {});
  }

  void _refreshAchievementsBloc() {
    if (mounted) {
      context.read<AchievementsBloc>().add(const LoadAchievements());
    }
  }

  void _confirmAction(String title, String message, VoidCallback action) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.error, width: 0.5),
        ),
        title: Row(
          children: [
            const Icon(Icons.warning_amber_rounded, color: AppColors.error),
            const SizedBox(width: 8),
            Text(title, style: const TextStyle(color: AppColors.textPrimary)),
          ],
        ),
        content: Text(
          message,
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              action();
            },
            child: const Text(
              'Do it',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }

  void _showEasterEgg() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.secondary, width: 0.5),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              '> You found the hidden hatch.',
              style: TextStyle(
                fontFamily: 'monospace',
                color: AppColors.primary,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              '> The mines whisper your name...',
              style: TextStyle(
                fontFamily: 'monospace',
                color: AppColors.warning,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              '> 4 8 15 16 23 42',
              style: TextStyle(
                fontFamily: 'monospace',
                color: AppColors.error,
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Mine Crawler Dev Build',
              style: context.textTheme.labelSmall?.copyWith(
                color: AppColors.textTertiary,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Close the hatch'),
          ),
        ],
      ),
    );
  }
}
