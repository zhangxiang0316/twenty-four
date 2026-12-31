import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 玩家进度：每关拿到的最好星星、解锁进度、总题数、累计星星。
class ProgressStore extends ChangeNotifier {
  ProgressStore._(this._prefs);

  static const _keyBestStars = 'best_stars_v1';
  static const _keySolvedCount = 'solved_count_v1';
  static const _keyTotalStars = 'total_stars_v1';

  final SharedPreferences _prefs;
  final Map<int, int> _bestStars = {};
  int _solvedCount = 0;
  int _totalStars = 0;

  static Future<ProgressStore> load() async {
    final prefs = await SharedPreferences.getInstance();
    final store = ProgressStore._(prefs);
    store._read();
    return store;
  }

  void _read() {
    final raw = _prefs.getStringList(_keyBestStars) ?? const [];
    for (final item in raw) {
      final parts = item.split(':');
      if (parts.length == 2) {
        final id = int.tryParse(parts[0]);
        final stars = int.tryParse(parts[1]);
        if (id != null && stars != null) _bestStars[id] = stars;
      }
    }
    _solvedCount = _prefs.getInt(_keySolvedCount) ?? 0;
    _totalStars = _prefs.getInt(_keyTotalStars) ?? 0;
  }

  int _flush() {
    final items = _bestStars.entries.map((e) => '${e.key}:${e.value}').toList()
      ..sort();
    unawaited(_prefs.setStringList(_keyBestStars, items));
    unawaited(_prefs.setInt(_keySolvedCount, _solvedCount));
    unawaited(_prefs.setInt(_keyTotalStars, _totalStars));
    return _bestStars.values.fold(0, (a, b) => a + b);
  }

  /// 某关拿到的最好星星（0 表示还没通过）。
  int bestStars(int levelId) => _bestStars[levelId] ?? 0;

  /// 关卡是否解锁：第 1 关默认解锁，其余需要前一关通过。
  bool isUnlocked(int levelId) {
    if (levelId <= 1) return true;
    return bestStars(levelId - 1) > 0;
  }

  int get solvedCount => _solvedCount;

  int get totalStars => _totalStars;

  /// 记录一次作答。
  Future<void> recordSolved({
    required int levelId,
    required int stars,
    bool freePlay = false,
  }) async {
    if (freePlay) {
      _solvedCount++;
      _flush();
      notifyListeners();
      return;
    }
    final previous = _bestStars[levelId] ?? 0;
    if (stars > previous) {
      _totalStars += stars - previous;
      _bestStars[levelId] = stars;
    }
    _solvedCount++;
    _flush();
    notifyListeners();
  }
}
