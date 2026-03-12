import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../../app/di.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/datasources/skins_local_datasource.dart';
import '../../domain/entities/cell_skin.dart';

@RoutePage()
class SkinsPage extends StatefulWidget {
  const SkinsPage({super.key});

  @override
  State<SkinsPage> createState() => _SkinsPageState();
}

class _SkinsPageState extends State<SkinsPage> {
  final _datasource = getIt<SkinsLocalDataSource>();
  late CellSkinId _activeSkin;
  late Set<CellSkinId> _unlockedSkins;

  @override
  void initState() {
    super.initState();
    _activeSkin = _datasource.getActiveSkin();
    _unlockedSkins = _datasource.getUnlockedSkins();
  }

  Future<void> _equipSkin(CellSkinId id) async {
    await _datasource.setActiveSkin(id);
    setState(() => _activeSkin = id);
  }

  @override
  Widget build(BuildContext context) {
    final skins = CellSkin.all;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cell Skins'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.router.maybePop(),
        ),
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 0.60,
        ),
        itemCount: skins.length,
        itemBuilder: (context, index) {
          final skin = skins[index];
          final isUnlocked = _unlockedSkins.contains(skin.id);
          final isActive = _activeSkin == skin.id;

          return _SkinCard(
            skin: skin,
            isUnlocked: isUnlocked,
            isActive: isActive,
            onTap: () {
              if (isUnlocked) {
                _equipSkin(skin.id);
              } else {
                _showLockedDialog(context, skin);
              }
            },
          );
        },
      ),
    );
  }

  void _showLockedDialog(BuildContext context, CellSkin skin) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.cardBorder),
        ),
        title: Row(
          children: [
            const Icon(
              Icons.lock_outline_rounded,
              color: AppColors.textTertiary,
            ),
            const SizedBox(width: 8),
            Text(
              skin.name,
              style: const TextStyle(color: AppColors.textPrimary),
            ),
          ],
        ),
        content: Text(
          'Unlock condition: ${skin.unlockCondition}',
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}

class _SkinCard extends StatelessWidget {
  final CellSkin skin;
  final bool isUnlocked;
  final bool isActive;
  final VoidCallback onTap;

  const _SkinCard({
    required this.skin,
    required this.isUnlocked,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface.withAlpha(180),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isActive
                ? AppColors.primary
                : AppColors.cardBorder.withAlpha(100),
            width: isActive ? 2 : 1,
          ),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: AppColors.primary.withAlpha(40),
                    blurRadius: 12,
                    spreadRadius: 1,
                  ),
                ]
              : null,
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Preview grid
              _CellPreview(skin: skin, isUnlocked: isUnlocked),

              const SizedBox(height: 10),

              // Name + description + unlock condition
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Name row
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            skin.name,
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(
                                  color: isUnlocked
                                      ? AppColors.textPrimary
                                      : AppColors.textSecondary,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ),
                        if (isActive)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withAlpha(30),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              'EQUIPPED',
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 9,
                                    letterSpacing: 0.8,
                                  ),
                            ),
                          )
                        else if (!isUnlocked)
                          const Icon(
                            Icons.lock_outline_rounded,
                            size: 16,
                            color: AppColors.textTertiary,
                          ),
                      ],
                    ),

                    const SizedBox(height: 4),

                    // Description
                    Flexible(
                      child: Text(
                        skin.description,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                          fontSize: 11,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),

                    const Spacer(),

                    // Unlock condition for locked skins
                    if (!isUnlocked)
                      Text(
                        skin.unlockCondition,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: AppColors.textTertiary,
                          fontSize: 10,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CellPreview extends StatelessWidget {
  final CellSkin skin;
  final bool isUnlocked;

  const _CellPreview({required this.skin, required this.isUnlocked});

  @override
  Widget build(BuildContext context) {
    final opacity = isUnlocked ? 1.0 : 0.4;

    return AspectRatio(
      aspectRatio: 1,
      child: Opacity(
        opacity: opacity,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: skin.borderGlow.withAlpha(80), width: 1),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(9),
            child: GridView.count(
              crossAxisCount: 3,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              children: [
                // Row 1: unrevealed cells with one flagged
                _cell(skin.unrevealedColor),
                _cell(skin.unrevealedColor),
                _flagCell(skin),
                // Row 2: mix of revealed and unrevealed
                _cell(skin.revealedColor),
                _numberCell(skin, '2'),
                _cell(skin.unrevealedColor),
                // Row 3: revealed cells
                _numberCell(skin, '1'),
                _cell(skin.revealedColor),
                _numberCell(skin, '3'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _cell(Color color) {
    return Container(
      decoration: BoxDecoration(
        color: color,
        border: Border.all(color: Colors.black.withAlpha(30), width: 0.5),
      ),
    );
  }

  Widget _flagCell(CellSkin skin) {
    return Container(
      decoration: BoxDecoration(
        color: skin.unrevealedColor,
        border: Border.all(color: Colors.black.withAlpha(30), width: 0.5),
      ),
      child: Center(
        child: Icon(Icons.flag_rounded, size: 14, color: skin.flagColor),
      ),
    );
  }

  Widget _numberCell(CellSkin skin, String number) {
    return Container(
      decoration: BoxDecoration(
        color: skin.revealedColor,
        border: Border.all(color: Colors.black.withAlpha(30), width: 0.5),
      ),
      child: Center(
        child: Text(
          number,
          style: TextStyle(
            color: skin.numberStyleVariant,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
      ),
    );
  }
}
