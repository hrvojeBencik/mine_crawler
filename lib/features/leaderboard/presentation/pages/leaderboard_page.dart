import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/services/analytics_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../domain/entities/leaderboard_entry.dart';
import '../bloc/leaderboard_bloc.dart';
import '../bloc/leaderboard_event.dart';
import '../bloc/leaderboard_state.dart';

@RoutePage()
class LeaderboardPage extends StatefulWidget {
  const LeaderboardPage({super.key});

  @override
  State<LeaderboardPage> createState() => _LeaderboardPageState();
}

class _LeaderboardPageState extends State<LeaderboardPage> {
  late final LeaderboardBloc _bloc;
  String _selectedMode = 'endless';
  String? _selectedClassicSize;

  static const _classicSizes = ['small', 'medium', 'large', 'unlimited'];

  @override
  void initState() {
    super.initState();
    _bloc = getIt<LeaderboardBloc>();
    _loadScores();
    getIt<AnalyticsService>().logLeaderboardViewed(mode: _selectedMode);
  }

  void _loadScores() {
    _bloc.add(LoadTopScores(
      mode: _selectedMode,
      classicSize: _selectedClassicSize,
    ));

    final authState = context.read<AuthBloc>().state;
    if (authState.user != null) {
      _bloc.add(LoadUserScores(uid: authState.user!.uid));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _bloc,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(title: const Text('Leaderboard')),
        body: Column(
          children: [
            _buildModeSelector(),
            if (_selectedMode == 'classic') _buildClassicSizeSelector(),
            Expanded(child: _buildScoresList()),
          ],
        ),
      ),
    );
  }

  Widget _buildModeSelector() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Row(
        children: [
          Expanded(
            child: _ModeChip(
              label: 'Endless',
              isSelected: _selectedMode == 'endless',
              onTap: () {
                setState(() {
                  _selectedMode = 'endless';
                  _selectedClassicSize = null;
                });
                _loadScores();
              },
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _ModeChip(
              label: 'Classic',
              isSelected: _selectedMode == 'classic',
              onTap: () {
                setState(() {
                  _selectedMode = 'classic';
                  _selectedClassicSize = 'small';
                });
                _loadScores();
              },
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _ModeChip(
              label: 'Hardcore',
              isSelected: _selectedMode == 'hardcore',
              accentColor: const Color(0xFFEF5350),
              onTap: () {
                setState(() {
                  _selectedMode = 'hardcore';
                  _selectedClassicSize = null;
                });
                _loadScores();
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildClassicSizeSelector() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      child: Row(
        children: _classicSizes.map((size) {
          final isSelected = _selectedClassicSize == size;
          return Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                left: size == _classicSizes.first ? 0 : 3,
                right: size == _classicSizes.last ? 0 : 3,
              ),
              child: GestureDetector(
                onTap: () {
                  setState(() => _selectedClassicSize = size);
                  _loadScores();
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primary.withAlpha(40)
                        : AppColors.surface,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.cardBorder.withAlpha(80),
                    ),
                  ),
                  child: Text(
                    size[0].toUpperCase() + size.substring(1),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.textSecondary,
                      fontSize: 12,
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildScoresList() {
    return BlocBuilder<LeaderboardBloc, LeaderboardState>(
      builder: (context, state) {
        if (state.status == LeaderboardStatus.loading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state.status == LeaderboardStatus.error) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.cloud_off_rounded,
                    size: 48, color: AppColors.textTertiary),
                const SizedBox(height: 12),
                Text(
                  state.errorMessage ?? 'Could not load leaderboard.',
                  style: context.textTheme.bodyMedium
                      ?.copyWith(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 16),
                TextButton(
                  onPressed: _loadScores,
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        if (state.topScores.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.leaderboard_rounded,
                    size: 48, color: AppColors.textTertiary),
                const SizedBox(height: 12),
                Text(
                  'No scores yet. Be the first!',
                  style: context.textTheme.bodyMedium
                      ?.copyWith(color: AppColors.textSecondary),
                ),
              ],
            ),
          );
        }

        final authState = context.read<AuthBloc>().state;
        final currentUid = authState.user?.uid;

        return RefreshIndicator(
          onRefresh: () async => _loadScores(),
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: state.topScores.length,
            itemBuilder: (context, index) {
              final entry = state.topScores[index];
              final isCurrentUser = entry.uid == currentUid;
              return _LeaderboardTile(
                rank: index + 1,
                entry: entry,
                isCurrentUser: isCurrentUser,
              );
            },
          ),
        );
      },
    );
  }
}

class _ModeChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final Color? accentColor;

  const _ModeChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final color = accentColor ?? AppColors.primary;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? color.withAlpha(40)
              : AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? color
                : AppColors.cardBorder.withAlpha(80),
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: isSelected ? color : AppColors.textSecondary,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}

class _LeaderboardTile extends StatelessWidget {
  final int rank;
  final LeaderboardEntry entry;
  final bool isCurrentUser;

  const _LeaderboardTile({
    required this.rank,
    required this.entry,
    required this.isCurrentUser,
  });

  @override
  Widget build(BuildContext context) {
    final Color rankColor;
    final IconData? rankIcon;

    switch (rank) {
      case 1:
        rankColor = const Color(0xFFFFD700);
        rankIcon = Icons.emoji_events_rounded;
      case 2:
        rankColor = const Color(0xFFC0C0C0);
        rankIcon = Icons.emoji_events_rounded;
      case 3:
        rankColor = const Color(0xFFCD7F32);
        rankIcon = Icons.emoji_events_rounded;
      default:
        rankColor = AppColors.textTertiary;
        rankIcon = null;
    }

    return GlassCard(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      borderColor: isCurrentUser ? AppColors.primary.withAlpha(120) : null,
      child: Row(
        children: [
          SizedBox(
            width: 36,
            child: rankIcon != null
                ? Icon(rankIcon, color: rankColor, size: 22)
                : Text(
                    '#$rank',
                    style: TextStyle(
                      color: rankColor,
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.username,
                  style: context.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: isCurrentUser
                        ? AppColors.primary
                        : AppColors.textPrimary,
                  ),
                ),
                if (isCurrentUser)
                  Text(
                    'You',
                    style: context.textTheme.bodySmall
                        ?.copyWith(color: AppColors.primary, fontSize: 10),
                  ),
              ],
            ),
          ),
          Text(
            _formatScore(entry.score),
            style: context.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.secondary,
            ),
          ),
        ],
      ),
    );
  }

  String _formatScore(int value) {
    if (value >= 1000000) return '${(value / 1000000).toStringAsFixed(1)}M';
    if (value >= 1000) return '${(value / 1000).toStringAsFixed(1)}K';
    return '$value';
  }
}
