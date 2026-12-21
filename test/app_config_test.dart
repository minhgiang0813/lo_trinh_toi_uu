import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lo_trinh_toi_uu/src/configs/app_config.dart';

void main() {
  test('phiên bản hiển thị khớp với pubspec.yaml', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final match = RegExp(
      r'^version:\s*([^+\s]+)',
      multiLine: true,
    ).firstMatch(pubspec);
    expect(match, isNotNull);
    expect(AppConfig.appVersion, match!.group(1));
  });
}
