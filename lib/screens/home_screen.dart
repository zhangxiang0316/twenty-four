import 'dart:math';

import 'package:flutter/material.dart';

import '../core/expr.dart';
import '../core/levels.dart';
import '../core/puzzle.dart';
import '../data/progress_store.dart';
import '../theme/app_palette.dart';
import '../widgets/star_row.dart';
import 'game_screen.dart';
import 'levels_screen.dart';

/// 首页：大按钮、总星星、入口。
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.progress});

  final ProgressStore progress;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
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

  void _refresh() => setState(() {});

  Future<void> _openLevels() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => LevelsScreen(progress: widget.progress),
      ),
    );
  }

  Future<void> _openFreePlay({bool addSubtractOnly = false}) async {
    final ops = addSubtractOnly
        ? <Op>{Op.add, Op.sub}
        : <Op>{Op.add, Op.sub, Op.mul, Op.div};
    final rng = Random();
    final level = LevelConfig(
      id: 0,
      name: addSubtractOnly ? '加减练习' : '四则混合',
      tagline: '自由练习',
      emoji: '🎲',
      ops: ops,
      puzzleCount: 1,
    );
    var puzzles = [
      for (var i = 0; i < 20; i++)
        PuzzleFactory.random(ops: ops, maxNumber: 10, random: rng),
    ];
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => StatefulBuilder(
          builder: (context, setState) => GameScreen(
            key: ObjectKey(puzzles),
            level: level,
            puzzles: puzzles,
            freePlay: true,
            onSolved: (puzzle, stars) async {
              await widget.progress.recordSolved(
                levelId: 0,
                stars: stars,
                freePlay: true,
              );
              // 自由练习：答对后立刻准备一道新题。
              setState(() {
                puzzles = [
                  PuzzleFactory.random(ops: ops, maxNumber: 10, random: rng),
                ];
              });
            },
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final progress = widget.progress;
    final nextLevel = _nextLevel(progress);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppPalette.skyGradient),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 18, 24, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const _Chip(icon: Icons.star_rounded, text: '0'),
                    _Chip(
                      icon: Icons.star_rounded,
                      text: '${progress.totalStars}',
                      color: AppPalette.sunny,
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                const Text('🧮', style: TextStyle(fontSize: 68)),
                const SizedBox(height: 6),
                Text(
                  '24 点小达人',
                  style: theme.textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.w900,
                    color: AppPalette.ink,
                    fontSize: 40,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '用 4 个数字，算出 24',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: AppPalette.inkLight,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 28),
                _BigCard(
                  title: '开始闯关',
                  subtitle: nextLevel == null
                      ? '全部关卡都通过啦，去复习一下吧'
                      : '下一站：第 ${nextLevel.id} 关 · ${nextLevel.name}',
                  emoji: nextLevel?.emoji ?? '🏆',
                  color: AppPalette.primary,
                  onTap: _openLevels,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _SmallCard(
                        emoji: '➕➖',
                        title: '加减练习',
                        subtitle: '只做加减法',
                        color: AppPalette.mint,
                        onTap: () => _openFreePlay(addSubtractOnly: true),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _SmallCard(
                        emoji: '✖️➗',
                        title: '四则混合',
                        subtitle: '加减乘除都来',
                        color: AppPalette.lavender,
                        onTap: _openFreePlay,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 26),
                _buildLevelTrail(theme, progress),
                const SizedBox(height: 22),
                Text(
                  '已经算对 ${progress.solvedCount} 道题啦',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppPalette.inkLight,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 14),
                TextButton.icon(
                  onPressed: _showHowToPlay,
                  icon: const Icon(Icons.help_outline_rounded, size: 20),
                  label: const Text('怎么玩？'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppPalette.inkLight,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  LevelConfig? _nextLevel(ProgressStore progress) {
    for (final level in kLevels) {
      if (progress.bestStars(level.id) == 0) return level;
    }
    return null;
  }

  Widget _buildLevelTrail(ThemeData theme, ProgressStore progress) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '我的关卡',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w900,
                color: AppPalette.ink,
              ),
            ),
            Text(
              '${progress.totalStars} / ${kLevels.length * 3} ⭐',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppPalette.inkLight,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 96,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: kLevels.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final level = kLevels[index];
              final unlocked = progress.isUnlocked(level.id);
              return _LevelBubble(
                level: level,
                stars: progress.bestStars(level.id),
                unlocked: unlocked,
                onTap: () => _openLevels(),
              );
            },
          ),
        ),
      ],
    );
  }

  void _showHowToPlay() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
        title: const Text('怎么玩？'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('1️⃣ 桌上有 4 个数字，目标是算出 24。'),
            SizedBox(height: 8),
            Text('2️⃣ 先点一个数字，再点 ＋ − × ÷，然后点第二个数字。'),
            SizedBox(height: 8),
            Text('3️⃣ 两个数会合成一个新数，继续算，最后剩下 24 就赢啦！'),
            SizedBox(height: 8),
            Text('💡 走不通时点“撤销”，卡住了点“提示”。'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('知道啦'),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.icon, required this.text, this.color});

  final IconData icon;
  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: color ?? AppPalette.inkLight),
          const SizedBox(width: 6),
          Text(
            text,
            style: const TextStyle(
              fontFamily: 'Nunito',
              fontWeight: FontWeight.w900,
              color: AppPalette.ink,
            ),
          ),
        ],
      ),
    );
  }
}

class _BigCard extends StatelessWidget {
  const _BigCard({
    required this.title,
    required this.subtitle,
    required this.emoji,
    required this.color,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String emoji;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [color, Color.lerp(color, Colors.white, 0.25)!],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.36),
              blurRadius: 24,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Row(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 46)),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontFamily: 'KuaiLe',
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontFamily: 'KuaiLe',
                      fontSize: 13,
                      color: Colors.white.withValues(alpha: 0.92),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.play_circle_fill_rounded,
                color: Colors.white, size: 44),
          ],
        ),
      ),
    );
  }
}

class _SmallCard extends StatelessWidget {
  const _SmallCard({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  final String emoji;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: color.withValues(alpha: 0.4), width: 2),
          boxShadow: AppPalette.softShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 26)),
            const SizedBox(height: 10),
            Text(
              title,
              style: const TextStyle(
                fontFamily: 'KuaiLe',
                fontSize: 17,
                fontWeight: FontWeight.w900,
                color: AppPalette.ink,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: const TextStyle(
                fontFamily: 'KuaiLe',
                fontSize: 12,
                color: AppPalette.inkLight,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LevelBubble extends StatelessWidget {
  const _LevelBubble({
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
  Widget build(BuildContext context) {
    final color = AppPalette.levelColor(level.id);
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 84,
        child: Column(
          children: [
            Container(
              width: 62,
              height: 62,
              decoration: BoxDecoration(
                color: unlocked ? Colors.white : Colors.white.withValues(alpha: 0.55),
                shape: BoxShape.circle,
                border: Border.all(
                  color: unlocked ? color : AppPalette.inkLight.withValues(alpha: 0.3),
                  width: 3,
                ),
                boxShadow: unlocked ? AppPalette.softShadow : null,
              ),
              alignment: Alignment.center,
              child: unlocked
                  ? Text(level.emoji, style: const TextStyle(fontSize: 28))
                  : Icon(Icons.lock_rounded,
                      color: AppPalette.inkLight.withValues(alpha: 0.6)),
            ),
            const SizedBox(height: 6),
            Text(
              '第${level.id}关',
              style: const TextStyle(
                fontFamily: 'KuaiLe',
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: AppPalette.ink,
              ),
            ),
            StarRow(stars: stars, size: 11, max: 3),
          ],
        ),
      ),
    );
  }
}
