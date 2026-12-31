import 'package:flutter/services.dart';

/// 统一的轻触反馈封装，桌面/模拟器上不支持时静默忽略。
class Haptics {
  const Haptics._();

  static void tap() {
    HapticFeedback.lightImpact().catchError((_) {});
  }

  static void success() {
    HapticFeedback.mediumImpact().catchError((_) {});
  }
}
