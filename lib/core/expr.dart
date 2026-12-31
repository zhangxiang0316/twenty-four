/// 四则运算符。
enum Op {
  add('+', 1),
  sub('−', 1),
  mul('×', 2),
  div('÷', 2);

  const Op(this.symbol, this.precedence);

  final String symbol;
  final int precedence;

  bool get isAdditive => this == Op.add || this == Op.sub;

  /// 算术逆运算（用于撤销）。
  Op get inverse => switch (this) {
        Op.add => Op.sub,
        Op.sub => Op.add,
        Op.mul => Op.div,
        Op.div => Op.mul,
      };
}

/// 表达式树：数字或一次运算。
sealed class Expr {
  const Expr();

  int get leafCount;

  bool get isAtom => leafCount == 1;

  bool uses(Op op);
}

class Num extends Expr {
  const Num(this.value);

  final int value;

  @override
  int get leafCount => 1;

  @override
  bool uses(Op op) => false;

  @override
  String toString() => '$value';
}

class Bin extends Expr {
  const Bin(this.op, this.left, this.right);

  final Op op;
  final Expr left;
  final Expr right;

  @override
  int get leafCount => left.leafCount + right.leafCount;

  @override
  bool uses(Op op) => this.op == op || left.uses(op) || right.uses(op);

  @override
  String toString() => '($left ${op.symbol} $right)';
}
