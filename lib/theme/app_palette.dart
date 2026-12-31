import 'package:flutter/material.dart';

/// 全 App 配色：明亮、温暖，适合小朋友。
class AppPalette {
  const AppPalette._();

  static const Color ink = Color(0xFF2F3B5C);
  static const Color inkLight = Color(0xFF7A87A8);

  static const Color primary = Color(0xFFFF8A3D);
  static const Color primaryDark = Color(0xFFE86A1E);
  static const Color mint = Color(0xFF35C99B);
  static const Color sunny = Color(0xFFFFC93C);
  static const Color peach = Color(0xFFFF9F7A);
  static const Color lavender = Color(0xFF9B8CFF);
  static const Color sky = Color(0xFF57B9FF);
  static const Color berry = Color(0xFFFF6F91);

  static const LinearGradient skyGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFE9F5FF), Color(0xFFF7F1FF), Color(0xFFFFF6EC)],
  );

  static List<BoxShadow> get softShadow => [
        BoxShadow(
          color: ink.withValues(alpha: 0.10),
          blurRadius: 18,
          offset: const Offset(0, 8),
        ),
      ];

  static List<BoxShadow> get liftedShadow => [
        BoxShadow(
          color: ink.withValues(alpha: 0.16),
          blurRadius: 26,
          offset: const Offset(0, 14),
        ),
      ];

  static const List<Color> levelColors = [
    Color(0xFFFF8A3D),
    Color(0xFFFFB03A),
    Color(0xFF35C99B),
    Color(0xFF33C3E8),
    Color(0xFF57A0FF),
    Color(0xFF9B8CFF),
    Color(0xFFE47CD6),
    Color(0xFFFF6F91),
  ];

  static Color levelColor(int levelId) =>
      levelColors[(levelId - 1) % levelColors.length];
}
