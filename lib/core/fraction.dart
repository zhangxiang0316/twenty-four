/// 精确分数，避免 24 点里除法带来的浮点误差。
class Fraction implements Comparable<Fraction> {
  const Fraction._(this.n, this.d);

  /// 构造时自动约分，并保证分母为正。
  factory Fraction(int n, [int d = 1]) {
    if (d == 0) throw ArgumentError('分母不能为 0');
    var num = n;
    var den = d;
    if (den < 0) {
      num = -num;
      den = -den;
    }
    final g = _gcd(num.abs(), den);
    final divisor = g == 0 ? 1 : g;
    return Fraction._(num ~/ divisor, den ~/ divisor);
  }

  final int n;
  final int d;

  static const Fraction zero = Fraction._(0, 1);
  static const Fraction target = Fraction._(24, 1);

  static int _gcd(int a, int b) => b == 0 ? a : _gcd(b, a % b);

  bool get isZero => n == 0;

  bool get isInteger => d == 1;

  bool get isNegative => n < 0;

  Fraction operator +(Fraction other) => Fraction(n * other.d + other.n * d, d * other.d);

  Fraction operator -(Fraction other) => Fraction(n * other.d - other.n * d, d * other.d);

  Fraction operator *(Fraction other) => Fraction(n * other.n, d * other.d);

  Fraction operator /(Fraction other) {
    if (other.n == 0) throw ArgumentError('除数不能为 0');
    return Fraction(n * other.d, d * other.n);
  }

  Fraction get abs => Fraction(n.abs(), d);

  /// 整数显示成 `8`，分数显示成 `3/2`。
  String get display => d == 1 ? '$n' : '$n/$d';

  int get floorInt => n ~/ d;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Fraction && other.n == n && other.d == d;

  @override
  int get hashCode => Object.hash(n, d);

  @override
  int compareTo(Fraction other) => (n * other.d).compareTo(other.n * d);

  @override
  String toString() => display;
}
