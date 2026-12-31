import 'dart:math';

import 'expr.dart';
import 'levels.dart';
import 'solver.dart';

/// 一道 24 点题目。
class Puzzle {
  const Puzzle(this.numbers);

  final List<int> numbers;

  /// 该题在本关运算符限制下的所有（去重后的）解。
  List<Expr> solutionsFor(Set<Op> ops) =>
      Solver.solveNumbers(numbers, allowed: ops);

  bool get isSolvable => Solver.hasSolution(numbers);

  String get key {
    final sorted = [...numbers]..sort();
    return sorted.join(',');
  }

  @override
  String toString() => 'Puzzle($numbers)';
}

/// 出题器：每一关按“本关允许的运算符”生成一定有解的题目。
class PuzzleFactory {
  const PuzzleFactory._();

  /// 生成一整关的题目（固定种子，同一关每次打开题目一致）。
  static List<Puzzle> forLevel(LevelConfig level) {
    final rng = Random(level.id * 7919);
    final out = <Puzzle>[];
    final seen = <String>{};
    var guard = 0;
    while (out.length < level.puzzleCount && guard < 20000) {
      guard++;
      final numbers = _candidate(level, rng);
      if (numbers.any((n) => n < 1)) continue;
      if (!Solver.hasSolution(numbers, allowed: level.ops)) continue;
      if (!_isLevelSuitable(numbers, level)) continue;
      final puzzle = Puzzle(numbers);
      if (!seen.add(puzzle.key)) continue;
      out.add(Puzzle([...numbers]..shuffle(rng)));
    }
    return out;
  }

  /// 自由练习：随机出一道本关难度的题。
  static Puzzle random({
    Set<Op> ops = allOps,
    int maxNumber = 10,
    Random? random,
  }) {
    final rng = random ?? Random();
    for (var i = 0; i < 4000; i++) {
      final numbers = [for (var k = 0; k < 4; k++) 1 + rng.nextInt(maxNumber)];
      if (Solver.hasSolution(numbers, allowed: ops)) {
        return Puzzle(numbers..shuffle(rng));
      }
    }
    return const Puzzle([6, 6, 6, 6]);
  }

  static List<int> _candidate(LevelConfig level, Random rng) {
    if (level.ops.length == 1 && level.ops.contains(Op.add)) {
      // 纯加法关：直接凑出和为 24 的四个数，每个数都控制在 1~12 之间。
      final maxPart = level.id == 1 ? 7 : 9;
      final a = 1 + rng.nextInt(maxPart);
      final b = 1 + rng.nextInt(maxPart);
      final c = 1 + rng.nextInt(maxPart);
      final d = 24 - a - b - c;
      if (d < 1 || d > 12) return const [-1, -1, -1, -1];
      return [a, b, c, d];
    }
    final maxNumber = switch (level.id) {
      <= 2 => 8,
      <= 4 => 9,
      <= 8 => 10,
      _ => 13,
    };
    return [for (var k = 0; k < 4; k++) 1 + rng.nextInt(maxNumber)];
  }

  /// 关卡适配：
  /// - 加减关：任何中间结果都得是正整数，避免小朋友算出负数。
  /// - 乘除关：允许分数，但难度较低的关尽量保证有整数解。
  static bool _isLevelSuitable(List<int> numbers, LevelConfig level) {
    final solutions = Solver.solveNumbers(numbers, allowed: level.ops);
    if (solutions.isEmpty) return false;
    if (level.id <= 4) {
      final ok = solutions.any(
        (s) => intermediateValues(s).every((v) => v.isInteger && !v.isNegative),
      );
      return ok;
    }
    if (level.id <= 6) {
      return solutions.any((s) => intermediateValues(s).every((v) => v.isInteger));
    }
    return true;
  }
}
