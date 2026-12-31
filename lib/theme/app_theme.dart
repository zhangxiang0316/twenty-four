import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_palette.dart';

/// App 主题：圆角、粗体、大号字，适合小朋友。
class AppTheme {
  const AppTheme._();

  static ThemeData build() {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppPalette.primary,
        primary: AppPalette.primary,
        surface: Colors.white,
      ),
      scaffoldBackgroundColor: const Color(0xFFF7F1FF),
      fontFamily: 'KuaiLe',
    );

    return base.copyWith(
      textTheme: base.textTheme.apply(
        bodyColor: AppPalette.ink,
        displayColor: AppPalette.ink,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
        titleTextStyle: TextStyle(
          fontFamily: 'KuaiLe',
          fontSize: 22,
          color: AppPalette.ink,
        ),
      ),
      splashFactory: InkSparkle.splashFactory,
    );
  }
}
