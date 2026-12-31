import 'package:flutter/material.dart';

import '../theme/app_palette.dart';

/// 带弹出反馈的圆角按钮，用于主要操作。
class BouncyButton extends StatefulWidget {
  const BouncyButton({
    super.key,
    required this.label,
    required this.onTap,
    this.color = AppPalette.primary,
    this.icon,
    this.expanded = true,
    this.textColor = Colors.white,
    this.compact = false,
  });

  final String label;
  final VoidCallback? onTap;
  final Color color;
  final IconData? icon;
  final bool expanded;
  final Color textColor;

  /// 紧凑模式：小字号、窄内边距，用于并排两个按钮的场景。
  final bool compact;

  @override
  State<BouncyButton> createState() => _BouncyButtonState();
}

class _BouncyButtonState extends State<BouncyButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    final content = Row(
      mainAxisSize: widget.expanded ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (widget.icon != null) ...[
          Icon(widget.icon, color: widget.textColor, size: widget.compact ? 18 : 22),
          const SizedBox(width: 6),
        ],
        Flexible(
          child: Text(
            widget.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: 'KuaiLe',
              fontSize: widget.compact ? 15 : 18,
              fontWeight: FontWeight.w700,
              color: widget.textColor,
            ),
          ),
        ),
      ],
    );

    return Opacity(
      opacity: enabled ? 1 : 0.45,
      child: GestureDetector(
        onTapDown: enabled ? (_) => setState(() => _down = true) : null,
        onTapCancel: enabled ? () => setState(() => _down = false) : null,
        onTapUp: enabled
            ? (_) {
                setState(() => _down = false);
                widget.onTap!();
              }
            : null,
        child: AnimatedScale(
          scale: _down ? 0.96 : 1,
          duration: const Duration(milliseconds: 110),
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: widget.compact ? 12 : 26,
              vertical: widget.compact ? 13 : 15,
            ),
            decoration: BoxDecoration(
              color: widget.color,
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: widget.color.withValues(alpha: 0.35),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: content,
          ),
        ),
      ),
    );
  }
}
