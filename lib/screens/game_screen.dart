import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../core/expr.dart';
import '../core/fraction.dart';
import '../core/levels.dart';
import '../core/puzzle.dart';
import '../core/solver.dart';
import '../theme/app_palette.dart';
import '../utils/haptics.dart';
import '../widgets/bouncy_button.dart';
import '../widgets/celebration_overlay.dart';
import '../widgets/number_tile.dart';
import '../widgets/operator_pad.dart';
import '../widgets/star_row.dart';

/// 一局游戏：一道题一张“牌桌”。
class GameScreen extends StatefulWidget {
  const GameScreen({
    super.key,
    required this.level,
    this.puzzles = const [],
    this.freePlay = false,
    this.onSolved,
  });

  final LevelConfig level;

  /// 关卡题目；自由练习时为空，随机生成。
  final List<Puzzle> puzzles;
  final bool freePlay;

  /// 答对一题时回调（记录进度）。
  final Future<void> Function(Puzzle puzzle, int stars)? onSolved;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with SingleTickerProviderStateMixin {
  late List<Term> _tiles;
  final List<List<Term>> _history = [];
  int _index = 0;
  int _hintsUsed = 0;
  int _restarts = 0;
  bool _won = false;
  String? _message;
  bool _showStuck = false;
  int? _selected;
  Op? _pendingOp;
  HintStep? _hint;
  Timer? _messageTimer;
  late final AnimationController _deal;

  late List<Puzzle> _puzzles;
  final Random _rng = Random();

  Puzzle get _puzzle => _puzzles[_index];

  int get _stars {
    var stars = 3;
    if (_hintsUsed > 0) stars--;
    if (_restarts >= 2) stars--;
    return stars < 1 ? 1 : stars;
  }

  @override
  void initState() {
    super.initState();
    _deal = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );
    _puzzles = widget.freePlay
        ? [
            PuzzleFactory.random(
              ops: widget.level.ops,
              maxNumber: widget.level.id == 0 ? 10 : 9,
              random: _rng,
            ),
          ]
        : widget.puzzles;
    _loadPuzzle(0);
  }

  @override
  void dispose() {
    _messageTimer?.cancel();
    _deal.dispose();
    super.dispose();
  }

  void _loadPuzzle(int index) {
    _index = index;
    _tiles = [for (final n in _puzzle.numbers) Term(Fraction(n), Num(n))];
    _history.clear();
    _won = false;
    _hintsUsed = 0;
    _restarts = 0;
    _selected = null;
    _pendingOp = null;
    _showStuck = false;
    _hint = null;
    _deal.forward(from: 0);
  }

  void _say(String text) {
    setState(() => _message = text);
    _messageTimer?.cancel();
    _messageTimer = Timer(const Duration(milliseconds: 1800), () {
      if (mounted) setState(() => _message = null);
    });
  }

  void _tapTile(int index) {
    if (_won) return;
    Haptics.tap();
    if (_selected == index) {
      setState(() => _selected = null);
      return;
    }
    if (_selected == null) {
      setState(() {
        _selected = index;
        _showStuck = false;
        _hint = null;
      });
      return;
    }
    if (_pendingOp == null) {
      setState(() => _selected = index);
      _say('先点一个运算符号');
      return;
    }
    _combine(_selected!, index, _pendingOp!);
  }

  void _tapOperator(Op op) {
    if (_won) return;
    Haptics.tap();
    if (_selected == null) {
      _say('先点一个数字，再点符号');
      return;
    }
    setState(() {
      _pendingOp = op;
      _showStuck = false;
      _hint = null;
    });
  }

  void _combine(int i, int j, Op op) {
    final a = _tiles[i];
    final b = _tiles[j];
    if (op == Op.div && b.value.isZero) {
      _say('不能除以 0 哦');
      return;
    }
    _history.add(List<Term>.of(_tiles));
    final result = a.combine(op, b);
    final next = <Term>[
      for (var k = 0; k < _tiles.length; k++)
        if (k != i && k != j) _tiles[k],
      result,
    ];
    setState(() {
      _selected = null;
      _pendingOp = null;
      _tiles = next;
    });
    Haptics.tap();

    if (_tiles.length == 1) {
      if (_tiles.single.value == Fraction.target) {
        _win();
      } else {
        setState(() => _showStuck = true);
        _say('结果是 ${_tiles.single.value.display}，不是 24 哦');
      }
      return;
    }
    if (!Solver.canReach(_tiles, allowed: widget.level.ops)) {
      setState(() => _showStuck = true);
    }
  }

  Future<void> _win() async {
    setState(() {
      _won = true;
      _selected = null;
      _pendingOp = null;
      _showStuck = false;
    });
    Haptics.success();
    await widget.onSolved?.call(_puzzle, _stars);
  }

  void _undo() {
    if (_history.isEmpty || _won) return;
    setState(() {
      _tiles = _history.removeLast();
      _showStuck = false;
      _hint = null;
      _selected = null;
      _pendingOp = null;
    });
  }

  void _restart() {
    setState(() {
      _restarts++;
      _tiles = [for (final n in _puzzle.numbers) Term(Fraction(n), Num(n))];
      _history.clear();
      _won = false;
      _showStuck = false;
      _hint = null;
      _selected = null;
      _pendingOp = null;
    });
    _deal.forward(from: 0);
  }

  void _useHint() {
    if (_won) return;
    final hint = Solver.findHint(_tiles, allowed: widget.level.ops);
    if (hint == null) {
      _say('这样已经算不出来啦，先撤销一步试试');
      return;
    }
    setState(() {
      _hint = hint;
      _hintsUsed++;
    });
  }

  void _nextPuzzle() {
    if (widget.freePlay) {
      setState(() {
        _puzzles = [
          PuzzleFactory.random(
            ops: widget.level.ops,
            maxNumber: 10,
            random: _rng,
          ),
        ];
        _loadPuzzle(0);
      });
      return;
    }
    if (_index + 1 >= _puzzles.length) {
      Navigator.of(context).pop(true);
      return;
    }
    setState(() => _loadPuzzle(_index + 1));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppPalette.skyGradient),
        child: SafeArea(
          child: Stack(
            children: [
              Column(
                children: [
                  _buildTopBar(theme),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        children: [
                          const Spacer(),
                          _buildTargetCard(theme),
                          const SizedBox(height: 18),
                          _buildBoard(theme),
                          SizedBox(height: 46, child: _buildMessage(theme)),
                          const Spacer(),
                          OperatorPad(
                            ops: widget.level.ops,
                            selected: _pendingOp,
                            onTap: _tapOperator,
                          ),
                          const SizedBox(height: 16),
                          _buildActionBar(),
                          const SizedBox(height: 12),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              if (_won)
                Positioned.fill(
                  child: CelebrationOverlay(
                    stars: _stars,
                    isLastPuzzle:
                        !widget.freePlay && _index + 1 >= _puzzles.length,
                    onNext: _nextPuzzle,
                    onHome: () => Navigator.of(context).pop(true),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 6, 18, 0),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.of(context).pop(_won),
            icon: const Icon(Icons.arrow_back_rounded),
            color: AppPalette.ink,
            tooltip: '返回',
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.freePlay
                      ? '自由练习'
                      : '第 ${widget.level.id} 关 · ${widget.level.name}',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                    color: AppPalette.ink,
                  ),
                ),
                Text(
                  widget.freePlay
                      ? '练到熟练为止'
                      : '第 ${_index + 1} / ${_puzzles.length} 题',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppPalette.inkLight,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          StarRow(stars: _stars, size: 20),
        ],
      ),
    );
  }

  Widget _buildTargetCard(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        boxShadow: AppPalette.softShadow,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            _tiles.length == 4 ? '用 4 个数' : '还剩 ${_tiles.length} 个数',
            style: theme.textTheme.titleMedium?.copyWith(
              color: AppPalette.inkLight,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(width: 10),
          AnimatedScale(
            scale: _won ? 1.18 : 1,
            duration: const Duration(milliseconds: 320),
            curve: Curves.elasticOut,
            child: Text(
              '= 24',
              style: theme.textTheme.displaySmall?.copyWith(
                fontFamily: 'Nunito',
                fontWeight: FontWeight.w900,
                color: _won ? AppPalette.mint : AppPalette.primary,
                fontSize: 32,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBoard(ThemeData theme) {
    return SizedBox(
      width: double.infinity,
      child: AnimatedBuilder(
        animation: _deal,
        builder: (context, _) {
          final t = Curves.easeOutBack.transform(_deal.value.clamp(0.0, 1.0));
          return Wrap(
            alignment: WrapAlignment.center,
            spacing: 14,
            runSpacing: 14,
            children: [
              for (var i = 0; i < _tiles.length; i++)
                Transform.scale(
                  scale: 0.7 + 0.3 * t,
                  child: Opacity(
                    opacity: _deal.value.clamp(0.0, 1.0),
                    child: NumberTile(
                      key: ValueKey('$_index-$i-${_tiles[i].expr}'),
                      term: _tiles[i],
                      selected: _selected == i,
                      dimmed: _selected != null && _selected != i,
                      hinted: _hint != null &&
                          (_hint!.a.expr == _tiles[i].expr ||
                              _hint!.b.expr == _tiles[i].expr),
                      onTap: () => _tapTile(i),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildMessage(ThemeData theme) {
    final hint = _hint;
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      child: hint != null
          ? _Pill(
              key: const ValueKey('hint'),
              color: AppPalette.sunny.withValues(alpha: 0.30),
              textColor: const Color(0xFF8A5A00),
              icon: Icons.lightbulb_rounded,
              text: '试试 ${hint.text}',
            )
          : _showStuck
              ? const _Pill(
                  key: ValueKey('stuck'),
                  color: Color(0x33FF9F7A),
                  textColor: Color(0xFFA0441B),
                  icon: Icons.refresh_rounded,
                  text: '这条路走不通啦，撤销一步试试',
                )
              : _message != null
                  ? _Pill(
                      key: ValueKey(_message),
                      color: Colors.white.withValues(alpha: 0.9),
                      textColor: AppPalette.ink,
                      icon: Icons.chat_bubble_rounded,
                      text: _message!,
                    )
                  : const SizedBox.shrink(),
    );
  }

  Widget _buildActionBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _ActionButton(
          icon: Icons.undo_rounded,
          label: '撤销',
          onTap: _history.isEmpty || _won ? null : _undo,
        ),
        _ActionButton(
          icon: Icons.lightbulb_outline_rounded,
          label: '提示',
          onTap: _won ? null : _useHint,
        ),
        _ActionButton(
          icon: Icons.restart_alt_rounded,
          label: '重来',
          onTap: _won ? null : _restart,
        ),
        _ActionButton(
          icon: Icons.visibility_outlined,
          label: '看答案',
          onTap: _won ? null : _showAnswer,
        ),
      ],
    );
  }

  void _showAnswer() {
    final solutions = _puzzle.solutionsFor(widget.level.ops);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '参考答案',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w900,
                    color: AppPalette.ink,
                  ),
            ),
            const SizedBox(height: 12),
            if (solutions.isEmpty)
              const Text('这组数没有解，换一题吧。')
            else
              ...solutions.take(3).map(
                    (s) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: Text(
                        '${formatExpr(s)} = 24',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontFamily: 'Nunito',
                              fontWeight: FontWeight.w800,
                              color: AppPalette.primary,
                            ),
                      ),
                    ),
                  ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: BouncyButton(
                label: '我明白啦',
                color: AppPalette.primary,
                onTap: () => Navigator.of(context).pop(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    super.key,
    required this.color,
    required this.textColor,
    required this.icon,
    required this.text,
  });

  final Color color;
  final Color textColor;
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: textColor),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: textColor,
                    fontWeight: FontWeight.w800,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({required this.icon, required this.label, this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Opacity(
      opacity: enabled ? 1 : 0.3,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Column(
            children: [
              Icon(icon, color: AppPalette.ink, size: 24),
              const SizedBox(height: 4),
              Text(
                label,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: AppPalette.ink,
                      fontWeight: FontWeight.w800,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
