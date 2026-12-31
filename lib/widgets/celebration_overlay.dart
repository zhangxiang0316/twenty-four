import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_palette.dart';
import 'bouncy_button.dart';
import 'star_row.dart';

/// 答对后的庆祝层：洒落的彩纸 + 星星 + 按钮。
class CelebrationOverlay extends StatefulWidget {
  const CelebrationOverlay({
    super.key,
    required this.stars,
    required this.onNext,
    required this.onHome,
    this.isLastPuzzle = false,
  });

  final int stars;
  final VoidCallback onNext;
  final VoidCallback onHome;
  final bool isLastPuzzle;

  @override
  State<CelebrationOverlay> createState() => _CelebrationOverlayState();
}

class _CelebrationOverlayState extends State<CelebrationOverlay>
    with TickerProviderStateMixin {
  late final AnimationController _card;
  late final AnimationController _confetti;

  @override
  void initState() {
    super.initState();
    _card = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 620),
    )..forward();
    _confetti = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..repeat();
  }

  @override
  void dispose() {
    _card.dispose();
    _confetti.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // 半透明遮罩
        Positioned.fill(
          child: ColoredBox(color: AppPalette.ink.withValues(alpha: 0.30)),
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: RepaintBoundary(
              child: AnimatedBuilder(
                animation: _confetti,
                builder: (context, _) => CustomPaint(
                  painter: _ConfettiPainter(_confetti.value),
                ),
              ),
            ),
          ),
        ),
        Center(
          child: ScaleTransition(
            scale: CurvedAnimation(parent: _card, curve: Curves.elasticOut),
            child: _buildCard(context),
          ),
        ),
      ],
    );
  }

  Widget _buildCard(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.fromLTRB(22, 24, 22, 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32),
        boxShadow: AppPalette.liftedShadow,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('🎉', style: TextStyle(fontSize: 46, height: 1.1)),
          const SizedBox(height: 6),
          Text(
            '算对啦！',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: AppPalette.primary,
                ),
          ),
          const SizedBox(height: 10),
          StarRow(stars: widget.stars, size: 30, animate: true),
          const SizedBox(height: 8),
          Text(
            widget.stars == 3 ? '完美！一次就做对，真棒！' : '再试一次就能拿到三颗星啦',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppPalette.inkLight,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: BouncyButton(
                  label: '回地图',
                  color: AppPalette.lavender,
                  compact: true,
                  onTap: widget.onHome,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: BouncyButton(
                  label: widget.isLastPuzzle ? '完成本关' : '下一题',
                  color: AppPalette.primary,
                  compact: true,
                  onTap: widget.onNext,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.progress);

  final double progress;

  static const _colors = [
    AppPalette.sunny,
    AppPalette.primary,
    AppPalette.mint,
    AppPalette.sky,
    AppPalette.lavender,
    AppPalette.berry,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final rng = math.Random(7);
    final paint = Paint();
    for (var i = 0; i < 46; i++) {
      final seedX = rng.nextDouble();
      final speed = 0.6 + rng.nextDouble() * 0.8;
      final phase = rng.nextDouble();
      final sizeFactor = 4 + rng.nextDouble() * 6;
      final color = _colors[i % _colors.length];
      final t = (progress * speed + phase) % 1.0;
      final x = seedX * size.width + math.sin(t * math.pi * 4 + i) * 18;
      final y = t * (size.height + 120) - 40;
      paint.color = color.withValues(alpha: 0.9);
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(t * math.pi * 6 + i);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset.zero,
            width: sizeFactor * 1.6,
            height: sizeFactor,
          ),
          const Radius.circular(2),
        ),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
