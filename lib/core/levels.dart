import 'expr.dart';

/// 一个关卡（一个大关）的配置。
class LevelConfig {
  const LevelConfig({
    required this.id,
    required this.name,
    required this.tagline,
    required this.emoji,
    required this.ops,
    required this.puzzleCount,
  });

  /// 1 起始的关卡编号。
  final int id;
  final String name;
  final String tagline;
  final String emoji;

  /// 本关允许使用的运算符。
  final Set<Op> ops;
  final int puzzleCount;

  bool get hasMultiply => ops.contains(Op.mul);
  bool get hasDivide => ops.contains(Op.div);
  bool get onlyAddSubtract => !hasMultiply && !hasDivide;
}

/// 12 个关卡，从纯加法一路走到四则混合。
const List<LevelConfig> kLevels = [
  LevelConfig(
    id: 1,
    name: '加法热身',
    tagline: '把 4 个数加起来',
    emoji: '🐣',
    ops: {Op.add},
    puzzleCount: 6,
  ),
  LevelConfig(
    id: 2,
    name: '加法小能手',
    tagline: '数字更大一点',
    emoji: '🐤',
    ops: {Op.add},
    puzzleCount: 6,
  ),
  LevelConfig(
    id: 3,
    name: '减法来啦',
    tagline: '加一加，再减一减',
    emoji: '🐥',
    ops: {Op.add, Op.sub},
    puzzleCount: 6,
  ),
  LevelConfig(
    id: 4,
    name: '加减混合',
    tagline: '小心减号的方向',
    emoji: '🐰',
    ops: {Op.add, Op.sub},
    puzzleCount: 6,
  ),
  LevelConfig(
    id: 5,
    name: '乘法初体验',
    tagline: '乘法让数字长大',
    emoji: '🐻',
    ops: {Op.add, Op.mul},
    puzzleCount: 6,
  ),
  LevelConfig(
    id: 6,
    name: '乘加混合',
    tagline: '先乘后加想一想',
    emoji: '🦊',
    ops: {Op.add, Op.sub, Op.mul},
    puzzleCount: 6,
  ),
  LevelConfig(
    id: 7,
    name: '除法登场',
    tagline: '把大数分一分',
    emoji: '🐼',
    ops: {Op.add, Op.sub, Op.mul, Op.div},
    puzzleCount: 6,
  ),
  LevelConfig(
    id: 8,
    name: '四则混合',
    tagline: '加减乘除一起用',
    emoji: '🦁',
    ops: {Op.add, Op.sub, Op.mul, Op.div},
    puzzleCount: 6,
  ),
  LevelConfig(
    id: 9,
    name: '数字变大',
    tagline: '1 到 13 的大数字',
    emoji: '🐯',
    ops: {Op.add, Op.sub, Op.mul, Op.div},
    puzzleCount: 6,
  ),
  LevelConfig(
    id: 10,
    name: '括号探险',
    tagline: '两个括号各算一半',
    emoji: '🐨',
    ops: {Op.add, Op.sub, Op.mul, Op.div},
    puzzleCount: 6,
  ),
  LevelConfig(
    id: 11,
    name: '分数魔法',
    tagline: '会有分数的出现哦',
    emoji: '🦄',
    ops: {Op.add, Op.sub, Op.mul, Op.div},
    puzzleCount: 6,
  ),
  LevelConfig(
    id: 12,
    name: '24 点大师',
    tagline: '最后一关，加油！',
    emoji: '👑',
    ops: {Op.add, Op.sub, Op.mul, Op.div},
    puzzleCount: 8,
  ),
];
