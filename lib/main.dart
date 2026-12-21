import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'src/app.dart';
import 'src/services/analytics_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Không chờ: mạng chậm hoặc Firebase lỗi cũng không làm chậm lúc mở app.
  unawaited(AnalyticsService.instance.init());
  runApp(const MainApp());
}
