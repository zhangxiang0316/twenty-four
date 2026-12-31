import 'package:flutter/material.dart';

import '../theme/app_palette.dart';

/// 三个星星的展示组件。
class StarRow extends StatelessWidget {
  const StarRow({
    super.key,
    required this.stars,
    this.size = 18,
    this.max = 3,
    this.animate = false,
  });

  final int stars;
  final double size;
  final int max;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < max; i++)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: size * 0.08),
            child: Icon(
              i < stars ? Icons.star_rounded : Icons.star_outline_rounded,
              size: size,
              color: i < stars ? AppPalette.sunny : AppPalette.inkLight.withValues(alpha: 0.4),
            ),
          ),
      ],
    );
  }
}
