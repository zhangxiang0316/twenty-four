import 'package:flutter/material.dart';

import '../core/levels.dart';
import '../core/puzzle.dart';
import '../data/progress_store.dart';
import '../theme/app_palette.dart';
import '../widgets/star_row.dart';
import 'game_screen.dart';

/// 关卡选择：12 个关卡，逐关解锁。
class LevelsScreen extends StatefulWidget {
  const LevelsScreen({super.key, required this.progress});

  final ProgressStore progress;

  @override
  State<LevelsScreen> createState() => _LevelsScreenState();
}

class _LevelsScreenState extends State<LevelsScreen> {
  @override
  void initState() {
    super.initState();
    widget.progress.addListener(_refresh);
  }

  @override
  void dispose() {
    widget.progress.removeListener(_refresh);
    super.dispose();
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  Future<void> _openLevel(LevelConfig level) async {
    if (!widget.progress.isUnlocked(level.id)) {
      _showLockedToast(level);
      return;
    }
    final puzzles = PuzzleFactory.forLevel(level);
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => GameScreen(
          level: level,
          puzzles: puzzles,
          onSolved: (puzzle, stars) => widget.progress.recordSolved(
            levelId: level.id,
            stars: stars,
          ),
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  void _showLockedToast(LevelConfig level) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('先通过第 ${level.id - 1} 关，才能解锁这一关哦'),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          backgroundColor: AppPalette.ink,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final progress = widget.progress;
    final width = MediaQuery.sizeOf(context).width;
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppPalette.skyGradient),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(6, 6, 20, 0),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.arrow_back_rounded),
                      color: AppPalette.ink,
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '选择关卡',
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w900,
                              color: AppPalette.ink,
                            ),
                          ),
                          Text(
                            '一共 ${kLevels.length} 关，从加法开始',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: AppPalette.inkLight,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.star_rounded,
                              color: AppPalette.sunny, size: 18),
                          const SizedBox(width: 4),
                          Text(
                            '${progress.totalStars}',
                            style: const TextStyle(
                              fontFamily: 'Nunito',
                              fontWeight: FontWeight.w900,
                              color: AppPalette.ink,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: width < 420 ? 2 : (width > 700 ? 4 : 3),
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    mainAxisExtent: 190,
                  ),
                  itemCount: kLevels.length,
                  itemBuilder: (context, index) {
                    final level = kLevels[index];
                    return _LevelCard(
                      level: level,
                      stars: progress.bestStars(level.id),
                      unlocked: progress.isUnlocked(level.id),
                      onTap: () => _openLevel(level),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LevelCard extends StatefulWidget {
  const _LevelCard({
    required this.level,
    required this.stars,
    required this.unlocked,
    required this.onTap,
  });

  final LevelConfig level;
  final int stars;
  final bool unlocked;
  final VoidCallback onTap;

  @override
  State<_LevelCard> createState() => _LevelCardState();
}

class _LevelCardState extends State<_LevelCard> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final level = widget.level;
    final color = AppPalette.levelColor(level.id);
    final theme = Theme.of(context);
    final cleared = widget.stars > 0;

    return GestureDetector(
      onTapDown: (_) => setState(() => _down = true),
      onTapCancel: () => setState(() => _down = false),
      onTapUp: (_) {
        setState(() => _down = false);
        widget.onTap();
      },
      child: AnimatedScale(
        scale: _down ? 0.96 : 1,
        duration: const Duration(milliseconds: 120),
        child: Opacity(
          opacity: widget.unlocked ? 1 : 0.6,
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: widget.unlocked ? Colors.white : const Color(0xFFF1F1F6),
              borderRadius: BorderRadius.circular(26),
              border: Border.all(
                color: widget.unlocked
                    ? color.withValues(alpha: 0.5)
                    : AppPalette.inkLight.withValues(alpha: 0.25),
                width: 2.5,
              ),
              boxShadow: widget.unlocked ? AppPalette.softShadow : null,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            '第 ${level.id} 关',
                            maxLines: 1,
                            style: TextStyle(
                              fontFamily: 'KuaiLe',
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: color,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const Spacer(),
                    if (!widget.unlocked)
                      const Icon(Icons.lock_rounded,
                          size: 18, color: AppPalette.inkLight)
                    else if (cleared)
                      const Icon(Icons.check_circle_rounded,
                          size: 18, color: AppPalette.mint),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  level.emoji,
                  style: const TextStyle(fontSize: 30, height: 1.1),
                ),
                const SizedBox(height: 6),
                Text(
                  level.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                    color: AppPalette.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  level.tagline,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppPalette.inkLight,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: StarRow(stars: widget.stars, size: 14),
                      ),
                    ),
                    const SizedBox(width: 4),
                    if (widget.unlocked)
                      Icon(Icons.play_arrow_rounded, color: color, size: 20),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
