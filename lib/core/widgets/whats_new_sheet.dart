import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../app/di.dart';
import '../../features/statistics/data/datasources/statistics_local_datasource.dart';
import '../constants/app_constants.dart';
import '../theme/app_colors.dart';

class _WhatsNewItem {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;

  const _WhatsNewItem({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
  });
}

class WhatsNewSheet extends StatelessWidget {
  const WhatsNewSheet({super.key});

  static const String _seenVersionKey = 'last_seen_whats_new_version';

  static const List<_WhatsNewItem> _items = [
    _WhatsNewItem(
      icon: Icons.upgrade_rounded,
      color: Color(0xFF00E5FF),
      title: 'Permanent Upgrade Shop',
      subtitle:
          'Spend coins on 5 passive perks for Endless runs: Gold Rush, Lucky Finder, Reinforced Heart, Wide Scanner & Score Surge.',
    ),
    _WhatsNewItem(
      icon: Icons.checklist_rounded,
      color: Color(0xFFFFD700),
      title: 'Daily Quests & Bonus Chest',
      subtitle:
          'Complete 3 quick tasks every day and open a +250 coin Bonus Chest.',
    ),
    _WhatsNewItem(
      icon: Icons.sports_esports_rounded,
      color: Color(0xFFE040FB),
      title: 'Challenge a Friend (Same Seed)',
      subtitle:
          'Share a Wordle-style biome emoji grid + Seed and battle on the exact same minefield.',
    ),
    _WhatsNewItem(
      icon: Icons.flag_rounded,
      color: Color(0xFFFF5252),
      title: 'Faster Hold-to-Flag',
      subtitle:
          'Hold any cell to flag quickly and reliably — customize hold speed anytime in Settings.',
    ),
    _WhatsNewItem(
      icon: Icons.auto_awesome_rounded,
      color: Color(0xFF4CAF50),
      title: 'Visual & Feel Polish',
      subtitle:
          'Crisper 3D tile bevels, mine-hit screen shake, combo bursts and a cleaner Home layout.',
    ),
  ];

  /// Shows the What's New sheet once per app version for returning players.
  /// Brand-new installs silently record the current version without interrupting.
  static Future<void> maybeShow(BuildContext context) async {
    final box = Hive.box(AppConstants.hiveSettingsBox);
    final lastSeen = box.get(_seenVersionKey) as String?;
    if (lastSeen == AppConstants.appVersion) return;

    await box.put(_seenVersionKey, AppConstants.appVersion);

    // Skip on brand-new installs so onboarding / first run isn't interrupted
    if (lastSeen == null) {
      try {
        final runs =
            getIt<StatisticsLocalDataSource>().getStats().totalRunsPlayed;
        if (runs == 0) return;
      } catch (_) {
        return;
      }
    }

    if (context.mounted) {
      await show(context);
    }
  }

  /// Opens the What's New sheet unconditionally (e.g. from Settings).
  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => const WhatsNewSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(
          top: BorderSide(color: Colors.white12),
          left: BorderSide(color: Colors.white12),
          right: BorderSide(color: Colors.white12),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.asset(
                      'assets/icon/logo.png',
                      width: 44,
                      height: 44,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "WHAT'S NEW",
                          style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.5,
                          ),
                        ),
                        Text(
                          'Mine Crawler v${AppConstants.appVersion}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(context).height * 0.5,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      for (final item in _items)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  color: item.color.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: item.color.withValues(alpha: 0.35),
                                  ),
                                ),
                                child: Icon(
                                  item.icon,
                                  color: item.color,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.title,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      item.subtitle,
                                      style: const TextStyle(
                                        color: AppColors.textSecondary,
                                        fontSize: 12,
                                        height: 1.35,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    "Awesome, let's crawl!",
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
