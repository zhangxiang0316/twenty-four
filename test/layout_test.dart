import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:twenty_four/core/levels.dart';
import 'package:twenty_four/core/puzzle.dart';
import 'package:twenty_four/data/progress_store.dart';
import 'package:twenty_four/screens/game_screen.dart';
import 'package:twenty_four/screens/home_screen.dart';
import 'package:twenty_four/screens/levels_screen.dart';
import 'package:twenty_four/theme/app_theme.dart';

/// 常见手机尺寸（逻辑像素）。
const _sizes = <String, Size>{
  'iPhone SE': Size(375, 667),
  'iPhone 15': Size(393, 852),
  'iPhone 15 Pro Max': Size(430, 932),
  '小屏安卓': Size(360, 640),
  '平板': Size(768, 1024),
};

Future<void> _pumpApp(WidgetTester tester, Widget home, Size size) async {
  tester.view.physicalSize = size * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(theme: AppTheme.build(), home: home),
  );
  await tester.pump(const Duration(milliseconds: 700));
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  for (final entry in _sizes.entries) {
    testWidgets('首页在 ${entry.key} 上布局正常', (tester) async {
      final progress = await ProgressStore.load();
      await _pumpApp(tester, HomeScreen(progress: progress), entry.value);
      expect(tester.takeException(), isNull);
      expect(find.text('24 点小达人'), findsOneWidget);
    });

    testWidgets('关卡页在 ${entry.key} 上布局正常', (tester) async {
      final progress = await ProgressStore.load();
      await _pumpApp(tester, LevelsScreen(progress: progress), entry.value);
      expect(tester.takeException(), isNull);
      expect(find.text('选择关卡'), findsOneWidget);
    });

    testWidgets('游戏页在 ${entry.key} 上布局正常', (tester) async {
      final level = kLevels[6];
      final puzzles = PuzzleFactory.forLevel(level);
      await _pumpApp(
        tester,
        GameScreen(level: level, puzzles: puzzles),
        entry.value,
      );
      expect(tester.takeException(), isNull);
      expect(find.text('第 7 关 · 除法登场'), findsOneWidget);
    });
  }

  testWidgets('答对 24 会弹出庆祝层', (tester) async {
    // 1 + 2 + 10 + 11 = 24
    const puzzle = Puzzle([1, 2, 10, 11]);
    await _pumpApp(
      tester,
      GameScreen(level: kLevels.first, puzzles: const [puzzle]),
      const Size(393, 852),
    );

    // 庆祝层的彩纸是无限循环动画，不能用 pumpAndSettle。
    Future<void> combine(String a, String symbol, String b) async {
      await tester.tap(find.text(a));
      await tester.pump();
      await tester.tap(find.text(symbol));
      await tester.pump();
      await tester.tap(find.text(b));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));
    }

    await combine('1', '+', '2'); // 3
    await combine('10', '+', '11'); // 21
    await combine('3', '+', '21'); // 24

    expect(tester.takeException(), isNull);
    expect(find.text('算对啦！'), findsOneWidget);
    // 只有一道题时按钮显示“完成本关”。
    expect(find.text('完成本关'), findsOneWidget);
  });

  testWidgets('点“看答案”能看到参考算式', (tester) async {
    const puzzle = Puzzle([1, 2, 10, 11]);
    await _pumpApp(
      tester,
      GameScreen(level: kLevels.first, puzzles: const [puzzle]),
      const Size(393, 852),
    );
    await tester.tap(find.text('看答案'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('参考答案'), findsOneWidget);
  });

  testWidgets('提示会给出一条可行的下一步', (tester) async {
    const puzzle = Puzzle([1, 2, 10, 11]);
    await _pumpApp(
      tester,
      GameScreen(level: kLevels.first, puzzles: const [puzzle]),
      const Size(393, 852),
    );
    await tester.tap(find.text('提示'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.textContaining('试试'), findsOneWidget);
  });
}
