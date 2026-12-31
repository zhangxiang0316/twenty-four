import 'package:flutter/material.dart';

import '../core/expr.dart';
import '../theme/app_palette.dart';

/// 运算符键盘：只显示本关允许的运算符。
class OperatorPad extends StatelessWidget {
  const OperatorPad({
    super.key,
    required this.ops,
    required this.onTap,
    this.selected,
  });

  final Set<Op> ops;
  final void Function(Op op) onTap;
  final Op? selected;

  static const Map<Op, Color> _colors = {
    Op.add: AppPalette.mint,
    Op.sub: AppPalette.sky,
    Op.mul: AppPalette.lavender,
    Op.div: AppPalette.berry,
  };

  @override
  Widget build(BuildContext context) {
    final ordered = [Op.add, Op.sub, Op.mul, Op.div].where(ops.contains).toList();
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (final op in ordered)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: ordered.length <= 2 ? 14 : 8),
            child: _OpButton(
              op: op,
              color: _colors[op]!,
              active: selected == op,
              size: ordered.length <= 2 ? 72 : 64,
              onTap: () => onTap(op),
            ),
          ),
      ],
    );
  }
}

class _OpButton extends StatefulWidget {
  const _OpButton({
    required this.op,
    required this.color,
    required this.active,
    required this.size,
    required this.onTap,
  });

  final Op op;
  final Color color;
  final bool active;
  final double size;
  final VoidCallback onTap;

  @override
  State<_OpButton> createState() => _OpButtonState();
}

class _OpButtonState extends State<_OpButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final scale = widget.active ? 1.06 : (_down ? 0.94 : 1.0);
    return Semantics(
      button: true,
      label: '运算符 ${widget.op.symbol}',
      child: GestureDetector(
        onTapDown: (_) => setState(() => _down = true),
        onTapCancel: () => setState(() => _down = false),
        onTapUp: (_) {
          setState(() => _down = false);
          widget.onTap();
        },
        child: AnimatedScale(
          scale: scale,
          duration: const Duration(milliseconds: 120),
          curve: Curves.easeOut,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            width: widget.size,
            height: widget.size,
            decoration: BoxDecoration(
              color: widget.active ? widget.color : widget.color.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(widget.size * 0.32),
              border: Border.all(
                color: widget.active ? Colors.white : widget.color.withValues(alpha: 0.5),
                width: 3,
              ),
              boxShadow: widget.active ? AppPalette.liftedShadow : null,
            ),
            alignment: Alignment.center,
            child: Text(
              widget.op.symbol,
              style: TextStyle(
                fontFamily: 'Nunito',
                fontSize: widget.size * 0.5,
                fontWeight: FontWeight.w900,
                height: 1.0,
                color: widget.active ? Colors.white : widget.color,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
