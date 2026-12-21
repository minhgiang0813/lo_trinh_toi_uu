import 'package:flutter_test/flutter_test.dart';
import 'package:lo_trinh_toi_uu/src/app.dart';
import 'package:lo_trinh_toi_uu/src/configs/app_config.dart';
import 'package:lo_trinh_toi_uu/src/screens/splash_screen.dart';
import 'package:lo_trinh_toi_uu/src/screens/trip_editor_screen.dart';

void main() {
  testWidgets('Màn hình chào hiện 1 giây rồi vào màn hình chính', (
    tester,
  ) async {
    await tester.pumpWidget(const MainApp());

    expect(find.text(AppConfig.appName), findsOneWidget);
    expect(find.textContaining(AppConfig.authorName), findsOneWidget);
    expect(find.textContaining(AppConfig.appVersion), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 900));
    expect(find.byType(TripEditorScreen), findsNothing);

    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();
    expect(find.byType(TripEditorScreen), findsOneWidget);
    expect(find.byType(SplashScreen), findsNothing);
  });
}
