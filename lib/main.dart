import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'data/progress_store.dart';
import 'screens/home_screen.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);
  final progress = await ProgressStore.load();
  runApp(TwentyFourApp(progress: progress));
}

class TwentyFourApp extends StatelessWidget {
  const TwentyFourApp({super.key, required this.progress});

  final ProgressStore progress;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '24 点小达人',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(),
      home: HomeScreen(progress: progress),
    );
  }
}
