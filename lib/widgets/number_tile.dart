import 'package:flutter/material.dart';

import '../core/solver.dart';
import '../theme/app_palette.dart';

/// 牌桌上的一张“数字卡”。
///
/// - 整数用大号数字，分数（如 3/2）自动缩小。
/// - 由运算得来的数字会在下方显示它的小算式，帮小朋友记住来历。
class NumberTile extends StatelessWidget {
  const NumberTile({
    super.key,
    required this.term,
    required this.onTap,
    this.selected = false,
    this.dimmed = false,
    this.hinted = false,
  });

  final Term term;
  final VoidCallback onTap;
  final bool selected;
  final bool dimmed;
  final bool hinted;

  @override
  Widget build(BuildContext context) {
    final value = term.value;
    final isFraction = !value.isInteger;
    final fromCalc = term.expr.leafCount > 1;

    final baseColor = selected
        ? AppPalette.sunny
        : hinted
            ? const Color(0xFFFFE08A)
            : fromCalc
                ? const Color(0xFFE8F7FF)
                : Colors.white;

    final borderColor = selected
        ? AppPalette.primary
        : fromCalc
            ? AppPalette.sky.withValues(alpha: 0.55)
            : Colors.white;

    return Semantics(
      button: true,
      label: '数字 ${value.display}',
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 180),
        opacity: dimmed ? 0.45 : 1,
        child: AnimatedScale(
          duration: const Duration(milliseconds: 180),
          scale: selected ? 1.05 : 1,
          child: GestureDetector(
            onTap: onTap,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 96,
              height: 112,
              decoration: BoxDecoration(
                color: baseColor,
                borderRadius: BorderRadius.circular(26),
                border: Border.all(color: borderColor, width: 3),
                boxShadow: selected ? AppPalette.liftedShadow : AppPalette.softShadow,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      value.display,
                      style: TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: isFraction ? 32 : 46,
                        height: 1.0,
                        fontWeight: FontWeight.w900,
                        color: AppPalette.ink,
                      ),
                    ),
                  ),
                  if (fromCalc) ...[
                    const SizedBox(height: 6),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        formatExpr(term.expr),
                        maxLines: 1,
                        style: const TextStyle(
                          fontFamily: 'Nunito',
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppPalette.inkLight,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
