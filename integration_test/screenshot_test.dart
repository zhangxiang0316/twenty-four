import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:twenty_four/core/levels.dart';
import 'package:twenty_four/core/puzzle.dart';
import 'package:twenty_four/data/progress_store.dart';
import 'package:twenty_four/screens/game_screen.dart';
import 'package:twenty_four/screens/home_screen.dart';
import 'package:twenty_four/screens/levels_screen.dart';
import 'package:twenty_four/theme/app_theme.dart';

/// 在真实设备 / 模拟器上跑一遍主要页面，并把截图写入 build/screenshots。
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  // 集成测试跑在模拟器沙盒里，写不了 Mac 的 build 目录；
  // 截图由 driver 回调在宿主机落盘，这里只负责触发。
  Future<void> shot(String name) async {
    await binding.takeScreenshot(name);
  }

  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('截图巡视：首页 / 关卡 / 答题 / 胜利', (tester) async {
    final progress = await ProgressStore.load();

    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.build(), home: HomeScreen(progress: progress)),
    );
    await tester.pump(const Duration(milliseconds: 900));
    await shot('01-home');

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(),
        home: LevelsScreen(key: const ValueKey('levels'), progress: progress),
      ),
    );
    await tester.pump(const Duration(milliseconds: 900));
    await shot('02-levels');

    // 第 5 关（乘加）的牌桌
    final level = kLevels[4];
    final puzzles = PuzzleFactory.forLevel(level);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(),
        home: GameScreen(
          key: const ValueKey('game-mul'),
          level: level,
          puzzles: puzzles,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 900));
    await shot('03-game');

    // 加减关卡牌桌
    final addLevel = kLevels.first;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(),
        home: GameScreen(
          key: const ValueKey('game-add'),
          level: addLevel,
          puzzles: PuzzleFactory.forLevel(addLevel),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 900));
    await shot('04-game-add');

    // 胜利庆祝层
    const puzzle = Puzzle([1, 2, 10, 11]);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(),
        home: GameScreen(
          key: const ValueKey('game-win'),
          level: addLevel,
          puzzles: const [puzzle],
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 700));

    Future<void> combine(String a, String symbol, String b) async {
      await tester.tap(find.text(a));
      await tester.pump();
      await tester.tap(find.text(symbol));
      await tester.pump();
      await tester.tap(find.text(b));
      await tester.pump(const Duration(milliseconds: 500));
    }

    await combine('1', '+', '2');
    await combine('10', '+', '11');
    await combine('3', '+', '21');
    await tester.pump(const Duration(milliseconds: 800));
    await shot('05-win');

    // 提示气泡
    final hintLevel = kLevels[3];
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(),
        home: GameScreen(
          key: const ValueKey('game-hint'),
          level: hintLevel,
          puzzles: PuzzleFactory.forLevel(hintLevel),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 700));
    await tester.tap(find.text('提示'));
    await tester.pump(const Duration(milliseconds: 500));
    await shot('06-hint');

  });
}
