import 'dart:io';

import 'package:integration_test/integration_test_driver_extended.dart';

/// 把模拟器里的截图写到宿主机的 build/screenshots 目录。
Future<void> main() async {
  final dir = Directory('build/screenshots');
  dir.createSync(recursive: true);
  await integrationDriver(
    onScreenshot: (name, bytes, [args]) async {
      final file = File('${dir.path}/$name.png');
      await file.writeAsBytes(bytes);
      return true;
    },
  );
}
