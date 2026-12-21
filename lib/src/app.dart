import 'package:material_ui/material_ui.dart';

import 'providers/trip_provider.dart';
import 'screens/splash_screen.dart';
import 'screens/trip_editor_screen.dart';
import 'theme/app_theme.dart';

class MainApp extends StatefulWidget {
  const MainApp({super.key});

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  final TripProvider _trip = TripProvider();

  @override
  void dispose() {
    _trip.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lộ trình tối ưu',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: SplashScreen(nextBuilder: (_) => TripEditorScreen(trip: _trip)),
    );
  }
}
