import 'package:flutter_test/flutter_test.dart';
import 'package:twenty_four/core/expr.dart';
import 'package:twenty_four/core/fraction.dart';
import 'package:twenty_four/core/levels.dart';
import 'package:twenty_four/core/puzzle.dart';
import 'package:twenty_four/core/solver.dart';

void main() {
  group('Fraction', () {
    test('约分与符号', () {
      expect(Fraction(6, 8), Fraction(3, 4));
      expect(Fraction(1, -2), Fraction(-1, 2));
      expect(Fraction(6, 3).display, '2');
      expect(Fraction(3, 2).display, '3/2');
    });

    test('四则运算', () {
      expect(Fraction(1, 3) + Fraction(1, 6), Fraction(1, 2));
      expect(Fraction(3, 4) - Fraction(1, 4), Fraction(1, 2));
      expect(Fraction(2, 3) * Fraction(3, 2), Fraction(1, 1));
      expect(Fraction(1) / Fraction(3), Fraction(1, 3));
    });
  });

  group('Solver', () {
    test('经典四则解法', () {
      expect(Solver.hasSolution([1, 3, 4, 6]), isTrue); // 6/(1-3/4)
      expect(Solver.hasSolution([3, 3, 8, 8]), isTrue); // 8/(3-8/3)
      expect(Solver.hasSolution([4, 4, 10, 10]), isTrue); // (10*10-4)/4
      expect(Solver.hasSolution([5, 5, 5, 1]), isTrue); // 5*(5-1/5)
    });

    test('无解情况', () {
      expect(Solver.hasSolution([1, 1, 1, 1]), isFalse);
      expect(Solver.hasSolution([1, 1, 1, 2]), isFalse);
    });

    test('纯加减关不会用到乘除', () {
      final solutions = Solver.solveNumbers(
        [8, 9, 3, 4],
        allowed: {Op.add, Op.sub},
      );
      expect(solutions, isNotEmpty);
      for (final s in solutions) {
        expect(s.uses(Op.mul), isFalse);
        expect(s.uses(Op.div), isFalse);
        expect(intermediateValues(s).every((v) => v.isInteger), isTrue);
      }
    });

    test('去重：交换律不产生重复解', () {
      final solutions = Solver.solveNumbers([6, 6, 6, 6]);
      expect(solutions, isNotEmpty);
      final keys = solutions.map(Solver.canonicalKey).toSet();
      expect(keys.length, solutions.length);
    });

    test('算式渲染带正确的括号', () {
      // (1 + 2) × (10 − 2) = 24
      const expr = Bin(
        Op.mul,
        Bin(Op.add, Num(1), Num(2)),
        Bin(Op.sub, Num(10), Num(2)),
      );
      expect(evaluate(expr), Fraction.target);
      expect(formatExpr(expr), '(1 + 2) × (10 − 2)');
    });

    test('提示给出的每一步都能走到 24', () {
      final terms = [for (final n in [1, 3, 4, 6]) Term(Fraction(n), Num(n))];
      final hint = Solver.findHint(terms);
      expect(hint, isNotNull);
      final step = hint!;
      final after = <Term>[
        for (final t in terms)
          if (t != step.a && t != step.b) t,
        Term(step.result, Bin(step.op, step.a.expr, step.b.expr)),
      ];
      expect(Solver.canReach(after), isTrue);
    });
  });

  group('关卡出题', () {
    test('每关都能生成足量可解题目，且不越级使用运算符', () {
      for (final level in kLevels) {
        final puzzles = PuzzleFactory.forLevel(level);
        expect(puzzles.length, level.puzzleCount, reason: '关卡 ${level.id}');
        final seen = <String>{};
        for (final puzzle in puzzles) {
          expect(puzzle.numbers.every((n) => n >= 1 && n <= 13), isTrue);
          expect(seen.add(puzzle.key), isTrue, reason: '关卡 ${level.id} 题目重复');
          final solutions = puzzle.solutionsFor(level.ops);
          expect(solutions, isNotEmpty, reason: '关卡 ${level.id} 出现无解题');
          for (final solution in solutions) {
            for (final op in Op.values) {
              if (solution.uses(op)) {
                expect(level.ops.contains(op), isTrue,
                    reason: '关卡 ${level.id} 用了禁用运算符 ${op.name}');
              }
            }
          }
        }
      }
    });

    test('前四关（纯加减）不出现负数与分数', () {
      for (final level in kLevels.where((l) => l.id <= 4)) {
        for (final puzzle in PuzzleFactory.forLevel(level)) {
          final solutions = puzzle.solutionsFor(level.ops);
          expect(
            solutions.any(
              (s) => intermediateValues(s)
                  .every((v) => v.isInteger && !v.isNegative),
            ),
            isTrue,
            reason: '第 ${level.id} 关 ${puzzle.numbers} 没有正整数解',
          );
        }
      }
    });

    test('自由练习出的题都有解', () {
      for (var i = 0; i < 20; i++) {
        final puzzle = PuzzleFactory.random(ops: {Op.add, Op.sub});
        expect(puzzle.isSolvable, isTrue);
        expect(puzzle.solutionsFor({Op.add, Op.sub}), isNotEmpty);
      }
    });
  });
}
