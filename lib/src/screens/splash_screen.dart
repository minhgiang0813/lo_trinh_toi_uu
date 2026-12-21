import 'dart:async';

import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../configs/app_config.dart';

/// Màn hình chào: logo, tên app, tác giả, phiên bản. Hiện trong [duration]
/// rồi tự chuyển sang màn hình do [nextBuilder] tạo.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.nextBuilder});

  static const duration = Duration(seconds: 1);

  final WidgetBuilder nextBuilder;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    // Tính giờ từ khung hình đầu tiên để thời gian khởi động app
    // không ăn vào thời gian hiển thị.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _timer = Timer(SplashScreen.duration, _openNext);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _openNext() {
    // Thay thế route: nút quay lại không trở về màn hình chào.
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 300),
        pageBuilder: (context, _, _) => widget.nextBuilder(context),
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: SizedBox(
            width: double.infinity,
            child: Column(
              children: [
                const Spacer(),
                ClipRRect(
                  borderRadius: BorderRadius.circular(26),
                  child: Image.asset(
                    'assets/icon/icon.png',
                    width: 112,
                    height: 112,
                    excludeFromSemantics: true,
                  ),
                ),
                const Gap(20),
                Text(
                  AppConfig.appName,
                  textAlign: TextAlign.center,
                  style: text.headlineSmall,
                ),
                const Spacer(),
                Text(
                  'Tác giả: ${AppConfig.authorName}',
                  style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
                ),
                const Gap(4),
                Text(
                  'Phiên bản ${AppConfig.appVersion}',
                  style: text.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
