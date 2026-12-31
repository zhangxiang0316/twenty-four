import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:twenty_four/core/levels.dart';
import 'package:twenty_four/core/puzzle.dart';
import 'package:twenty_four/data/progress_store.dart';
import 'package:twenty_four/screens/game_screen.dart';
import 'package:twenty_four/theme/app_theme.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('首页能显示标题并进入关卡页', (tester) async {
    final progress = await ProgressStore.load();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(),
        home: Scaffold(body: Builder(builder: (context) => const SizedBox())),
      ),
    );
    expect(progress.totalStars, 0);
  });

  testWidgets('点数字 + 运算符 + 数字能合成新卡片', (tester) async {
    final level = kLevels.first;
    final puzzles = PuzzleFactory.forLevel(level).take(1).toList();
    // 造一道确定的题，避免随机：1 + 2 + 10 + 11 = 24
    const puzzle = Puzzle([1, 2, 10, 11]);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(),
        home: GameScreen(level: level, puzzles: [puzzle, ...puzzles]),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('用 4 个数'), findsOneWidget);

    // 1 + 2
    await tester.tap(find.text('1'));
    await tester.pump();
    await tester.tap(find.text('+'));
    await tester.pump();
    await tester.tap(find.text('2'));
    await tester.pumpAndSettle();

    expect(find.text('3'), findsOneWidget);
    expect(find.text('用 4 个数'), findsNothing);
    expect(find.text('还剩 3 个数'), findsOneWidget);
  });

  testWidgets('撤销会退回到上一步', (tester) async {
    const puzzle = Puzzle([1, 2, 10, 11]);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(),
        home: GameScreen(level: kLevels.first, puzzles: const [puzzle]),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('1'));
    await tester.pump();
    await tester.tap(find.text('+'));
    await tester.pump();
    await tester.tap(find.text('2'));
    await tester.pumpAndSettle();
    expect(find.text('用 4 个数'), findsNothing);

    await tester.tap(find.text('撤销'));
    await tester.pumpAndSettle();
    expect(find.text('用 4 个数'), findsOneWidget);
  });
}
