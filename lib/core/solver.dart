import 'expr.dart';
import 'fraction.dart';

/// 全部四则运算。
const Set<Op> allOps = {Op.add, Op.sub, Op.mul, Op.div};

/// 当前桌面上的一个“数”：数值 + 它是怎么算出来的。
class Term {
  const Term(this.value, this.expr);

  final Fraction value;
  final Expr expr;

  Term combine(Op op, Term other) =>
      Term(applyOp(op, value, other.value), Bin(op, expr, other.expr));

  @override
  String toString() => '$expr = $value';
}

/// 一次提示：该把 [a] 和 [b] 用 [op] 合起来。
class HintStep {
  const HintStep({
    required this.a,
    required this.b,
    required this.op,
    required this.result,
  });

  final Term a;
  final Term b;
  final Op op;
  final Fraction result;

  String get text => '${a.value.display} ${op.symbol} ${b.value.display} = ${result.display}';
}

/// 执行一次运算。
Fraction applyOp(Op op, Fraction a, Fraction b) => switch (op) {
      Op.add => a + b,
      Op.sub => a - b,
      Op.mul => a * b,
      Op.div => a / b,
    };

/// 24 点求解器。
///
/// 穷举“先挑两个数算一下”的所有顺序与组合，用 [Fraction] 精确计算，
/// 四个数的全部搜索路径只有几千条，手机上也是瞬间完成。
class Solver {
  const Solver._();

  /// 对整数牌面求解，返回去重后的解的表达式。
  static List<Expr> solveNumbers(
    List<int> numbers, {
    int target = 24,
    Set<Op> allowed = allOps,
    int limit = 100,
  }) =>
      solveTerms(
        [for (final n in numbers) Term(Fraction(n), Num(n))],
        target: Fraction(target),
        allowed: allowed,
        limit: limit,
      );

  /// 对当前桌面（可能含分数）求解。
  static List<Expr> solveTerms(
    List<Term> terms, {
    Fraction target = Fraction.target,
    Set<Op> allowed = allOps,
    int limit = 100,
  }) {
    final results = <Expr>[];
    final seen = <String>{};

    void search(List<Term> items) {
      if (results.length >= limit) return;
      if (items.length == 1) {
        if (items.single.value == target) {
          final key = canonicalKey(items.single.expr);
          if (seen.add(key)) results.add(items.single.expr);
        }
        return;
      }
      for (var i = 0; i < items.length; i++) {
        for (var j = i + 1; j < items.length; j++) {
          if (results.length >= limit) return;
          final a = items[i];
          final b = items[j];
          final rest = <Term>[
            for (var k = 0; k < items.length; k++)
              if (k != i && k != j) items[k],
          ];

          void tryWith(Op op, Term left, Term right) {
            if (op == Op.div && right.value.isZero) return;
            search([...rest, left.combine(op, right)]);
          }

          if (allowed.contains(Op.add)) {
            tryWith(Op.add, a, b);
          }
          if (allowed.contains(Op.sub)) {
            tryWith(Op.sub, a, b);
            if (a.value != b.value) tryWith(Op.sub, b, a);
          }
          if (allowed.contains(Op.mul)) {
            tryWith(Op.mul, a, b);
          }
          if (allowed.contains(Op.div)) {
            tryWith(Op.div, a, b);
            if (!a.value.isZero) tryWith(Op.div, b, a);
          }
        }
      }
    }

    search(List<Term>.of(terms));
    return results;
  }

  /// 当前桌面是否还有希望（用于判断“走进死胡同”）。
  static bool canReach(
    List<Term> terms, {
    Fraction target = Fraction.target,
    Set<Op> allowed = allOps,
  }) =>
      solveTerms(terms, target: target, allowed: allowed, limit: 1).isNotEmpty;

  /// 有解吗（找到第一个就停）。
  static bool hasSolution(
    List<int> numbers, {
    int target = 24,
    Set<Op> allowed = allOps,
  }) =>
      solveNumbers(numbers, target: target, allowed: allowed, limit: 1).isNotEmpty;

  /// 给小朋友的提示：优先挑“结果是整数、运算符简单”的一步。
  static HintStep? findHint(
    List<Term> terms, {
    Fraction target = Fraction.target,
    Set<Op> allowed = allOps,
  }) {
    if (terms.length < 2) return null;
    final candidates = <HintStep>[];
    for (var i = 0; i < terms.length; i++) {
      for (var j = i + 1; j < terms.length; j++) {
        final a = terms[i];
        final b = terms[j];
        final rest = <Term>[
          for (var k = 0; k < terms.length; k++)
            if (k != i && k != j) terms[k],
        ];
        for (final op in allowed) {
          for (final pair in op == Op.sub || op == Op.div
              ? [[a, b], [b, a]]
              : [
                  [a, b]
                ]) {
            final left = pair[0];
            final right = pair[1];
            if (op == Op.div && right.value.isZero) continue;
            final value = applyOp(op, left.value, right.value);
            final restAfter = [...rest, Term(value, Bin(op, left.expr, right.expr))];
            if (!canReach(restAfter, target: target, allowed: allowed)) continue;
            candidates.add(HintStep(a: left, b: right, op: op, result: value));
          }
        }
      }
    }
    if (candidates.isEmpty) return null;
    candidates.sort((x, y) => _hintScore(x).compareTo(_hintScore(y)));
    return candidates.first;
  }

  static int _hintScore(HintStep step) {
    var score = 0;
    if (!step.result.isInteger) score += 6;
    if (step.result.isNegative) score += 4;
    switch (step.op) {
      case Op.add:
        score += 0;
      case Op.mul:
        score += 1;
      case Op.sub:
        score += 2;
      case Op.div:
        score += 3;
    }
    return score;
  }

  /// 结构化去重：加法 / 乘法交换左右视为同一个解。
  static String canonicalKey(Expr expr) {
    String walk(Expr e) {
      if (e is Num) return '${e.value}';
      final node = e as Bin;
      final left = walk(node.left);
      final right = walk(node.right);
      if (node.op == Op.add || node.op == Op.mul) {
        final parts = [left, right]..sort();
        return '(${node.op.name} ${parts.join(" ")})';
      }
      return '(${node.op.name} $left $right)';
    }

    return walk(expr);
  }
}

/// 把表达式渲染成小朋友看得懂的算式，例如 `(8 − 2) × (5 − 1)`。
String formatExpr(Expr expr) {
  String build(Expr e, Op? parent, bool isRightChild) {
    if (e is Num) return '${e.value}';
    final node = e as Bin;
    final left = build(node.left, node.op, false);
    final right = build(node.right, node.op, true);
    final text = '$left ${node.op.symbol} $right';
    var needParens = false;
    if (parent != null) {
      if (node.op.precedence < parent.precedence) {
        needParens = true;
      } else if (node.op.precedence == parent.precedence &&
          isRightChild &&
          (parent == Op.sub || parent == Op.div)) {
        needParens = true;
      }
    }
    return needParens ? '($text)' : text;
  }

  return build(expr, null, false);
}

/// 表达式里出现的所有中间结果（不含最后的 24），用于检查是否整数。
List<Fraction> intermediateValues(Expr expr) {
  final out = <Fraction>[];
  void walk(Expr e) {
    if (e is Num) return;
    final node = e as Bin;
    walk(node.left);
    walk(node.right);
    out.add(evaluate(node));
  }

  walk(expr);
  return out;
}

/// 计算一个表达式的值。
Fraction evaluate(Expr expr) {
  if (expr is Num) return Fraction(expr.value);
  final node = expr as Bin;
  return applyOp(node.op, evaluate(node.left), evaluate(node.right));
}
