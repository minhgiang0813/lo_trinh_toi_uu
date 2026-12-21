import 'dart:async';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';

import '../configs/app_config.dart';

/// Đếm lượt sử dụng bằng Firebase Analytics.
///
/// Số người dùng, người dùng mới và phiên truy cập do Firebase tự ghi nhận sau
/// khi khởi tạo. Chỉ hoạt động ở bản release và khi đã có cấu hình Firebase;
/// các trường hợp khác mọi hàm đều không làm gì, app vẫn chạy bình thường.
///
/// Không gửi tên địa điểm, địa chỉ hay tọa độ lên Firebase.
class AnalyticsService {
  AnalyticsService._();

  static final AnalyticsService instance = AnalyticsService._();

  FirebaseAnalytics? _analytics;

  Future<void> init() async {
    if (!kReleaseMode) return;
    // iOS chưa cấu hình Firebase (chưa có GoogleService-Info.plist).
    final android = !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
    if (kIsWeb ? !AppConfig.hasFirebaseWeb : !android) return;
    try {
      // Android đọc cấu hình từ android/app/google-services.json lúc build.
      await Firebase.initializeApp(
        options: kIsWeb
            ? const FirebaseOptions(
                apiKey: AppConfig.firebaseWebApiKey,
                appId: AppConfig.firebaseWebAppId,
                messagingSenderId: AppConfig.firebaseMessagingSenderId,
                projectId: AppConfig.firebaseProjectId,
                measurementId: AppConfig.firebaseMeasurementId,
              )
            : null,
      );
      final analytics = FirebaseAnalytics.instance;
      await analytics.setAnalyticsCollectionEnabled(true);
      _analytics = analytics;
    } catch (e) {
      Logger().w('Không bật được Firebase Analytics', error: e);
    }
  }

  /// Tính xong một lộ trình tối ưu.
  void routeOptimized({required int stopCount}) =>
      _log('route_optimized', {'stop_count': stopCount});

  /// Bấm nút mở lộ trình trong Google Maps.
  void googleMapsOpened({required int stopCount}) =>
      _log('google_maps_opened', {'stop_count': stopCount});

  void _log(String name, Map<String, Object> parameters) {
    final analytics = _analytics;
    if (analytics == null) return;
    unawaited(
      analytics
          .logEvent(name: name, parameters: parameters)
          .catchError((Object _) {}),
    );
  }
}
