# 24 点小达人 🧮

给小朋友练四则运算的 24 点闯关 App，Flutter 一套代码同时构建 **Android** 和 **iOS**。

> 玩法：桌面上有 4 个数字，用 ＋ − × ÷ 把它们算成 **24**。

## 界面预览

| 首页 | 关卡选择 |
| --- | --- |
| ![首页](docs/screenshots/home.png) | ![关卡选择](docs/screenshots/levels.png) |

| 答题（加减关） | 答对庆祝 | 提示气泡 |
| --- | --- | --- |
| ![答题](docs/screenshots/game.png) | ![答对庆祝](docs/screenshots/win.png) | ![提示](docs/screenshots/hint.png) |

截图来自 iPhone 17 Pro 模拟器（402×874pt @3x），由 `integration_test/screenshot_test.dart` 生成。

## 功能

- **12 个关卡，从易到难**
  - 第 1–2 关：只有加法（把 4 个数加起来）
  - 第 3–4 关：加法 + 减法
  - 第 5–6 关：加入乘法
  - 第 7 关起：加入除法，第 9 关起数字变成 1–13
  - 第 10 关「括号探险」、第 11 关「分数魔法」、第 12 关「24 点大师」
- **逐关解锁**：通过一关才解锁下一关，进度本地保存（shared_preferences）
- **三颗星评价**：不用提示、不重来才算满星
- **自由练习**：只练加减 / 四则混合，随机出题
- **对小朋友友好的操作**：先点数字 → 点运算符 → 再点数字，两张卡片合成一张新卡片，并显示这个小算式
- **随时帮一把**：撤销、提示（给出真正能走通的下一步，并用金色高亮该点的两张卡片）、重来、看答案
- **走不通会提示**：算错或走死路会告诉你「撤销一步试试」
- **奖励反馈**：答对时彩纸 + 星星动画 + 震动

## 运行

```bash
flutter pub get
flutter run                 # 默认跑在已连接的设备/模拟器
flutter test                # 单元测试 + 布局测试（32 个）
```

构建：

```bash
flutter build apk --release        # Android
flutter build appbundle --release  # Google Play
flutter build ios --release        # iOS（需要 Xcode 签名）
flutter build ipa --release        # 上传 App Store
```

## 目录结构

```
lib/
├── main.dart                    入口
├── core/                        纯 Dart 逻辑，不依赖 UI
│   ├── fraction.dart            精确分数（避免 1/3 之类的浮点误差）
│   ├── expr.dart                运算符与表达式树
│   ├── solver.dart              求解器：穷举 + 去重 + 提示
│   ├── levels.dart              12 个关卡配置
│   └── puzzle.dart              按关卡出题（保证可解、不越级）
├── data/progress_store.dart     本地进度（星星/解锁/答题数）
├── screens/
│   ├── home_screen.dart         首页
│   ├── levels_screen.dart       关卡选择
│   └── game_screen.dart         答题页面
├── widgets/                     数字卡片、运算符键盘、庆祝层、星星
├── theme/                       配色与主题
└── utils/haptics.dart           轻触震动
```

## 核心算法

**求解器**（`lib/core/solver.dart`）：每次从桌面上任取两个数，依次尝试 ＋ − × ÷（减法和除法两种顺序都试），把结果放回桌面，递归到只剩一个数时判断是否等于 24。用 `Fraction` 精确计算，所以 `8/(3-8/3)=24`、`6/(1-3/4)=24` 这类分数解不会因为浮点误差漏掉。

四个数的全部路径只有几千条，手机上也是瞬间完成。解出来后按交换律去重，提示功能只在「走完这一步仍然能到 24」的候选里挑，优先挑结果是正整数的、优先级简单的运算。

**出题**（`lib/core/puzzle.dart`）：每关用固定种子生成题目，保证

- 一定有解，且解只用到本关允许的运算符（第 1–2 关的解里绝不会出现减号）；
- 前四关（纯加减）保证存在一条中间结果都是**非负整数**的解法，不会让小朋友算到负数；
- 同一关内题目不重复。

## 测试

```bash
flutter test
```

- `test/solver_test.dart`：分数运算、经典难题、无解判定、去重、括号渲染、提示可达性
- `test/widget_test.dart`：点卡片合并、撤销
- `test/layout_test.dart`：iPhone SE / iPhone 15 / Pro Max / 小屏安卓 / 平板 5 种屏幕上的布局与交互

界面截图（需要模拟器）：

```bash
flutter drive --driver=test_driver/integration_test.dart \
  --target=integration_test/screenshot_test.dart -d <设备ID>
```

截图输出到 `build/screenshots/`。

## 打包备注

- iOS 最低版本已在 `ios/Runner.xcodeproj` 设为 **15.0**。
- Android 的 `applicationId` / iOS 的 Bundle ID 目前是占位的 `com.kidsgame.twentyFour`，上架前请改成自己的域名倒写。
- 字体使用 ZCOOL 快乐体（中文）与 Nunito（数字），均为 SIL Open Font License，可商用。
