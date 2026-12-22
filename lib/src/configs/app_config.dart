/// Cấu hình chung của app.
///
/// API key KHÔNG ghi thẳng vào code. Truyền khi chạy:
///   flutter run --dart-define=GOOGLE_MAPS_API_KEY=AIza...
/// hoặc dùng file: flutter run --dart-define-from-file=env.json
class AppConfig {
  AppConfig._();

  static const String googleApiKey = String.fromEnvironment(
    'GOOGLE_MAPS_API_KEY',
  );

  static bool get hasApiKey => googleApiKey.isNotEmpty;

  /// Cấu hình Firebase cho bản web (Android dùng google-services.json).
  static const String firebaseWebApiKey = String.fromEnvironment(
    'FIREBASE_WEB_API_KEY',
  );
  static const String firebaseWebAppId = String.fromEnvironment(
    'FIREBASE_WEB_APP_ID',
  );
  static const String firebaseMessagingSenderId = String.fromEnvironment(
    'FIREBASE_MESSAGING_SENDER_ID',
  );
  static const String firebaseProjectId = String.fromEnvironment(
    'FIREBASE_PROJECT_ID',
  );
  static const String firebaseMeasurementId = String.fromEnvironment(
    'FIREBASE_MEASUREMENT_ID',
  );

  static bool get hasFirebaseWeb =>
      firebaseWebApiKey.isNotEmpty &&
      firebaseWebAppId.isNotEmpty &&
      firebaseMessagingSenderId.isNotEmpty &&
      firebaseProjectId.isNotEmpty &&
      firebaseMeasurementId.isNotEmpty;

  /// Ngôn ngữ trả về từ Google (tên địa điểm, địa chỉ).
  static const String languageCode = 'vi';

  /// Vùng ưu tiên khi gợi ý địa chỉ (chỉ ưu tiên, không giới hạn).
  static const String regionCode = 'vn';

  /// Giới hạn điểm dừng trung gian khi Routes API tự sắp xếp thứ tự.
  static const int maxStops = 25;

  /// Thông tin hiển thị ở mục "Giới thiệu".
  static const String appName = 'Lộ trình tối ưu';

  /// Phiên bản hiển thị: cập nhật cùng `version` trong pubspec.yaml
  /// mỗi lần phát hành.
  static const String appVersion = '1.1.2';

  static const String authorName = 'Minh Giang';
  static const String authorEmail = 'minhgiang0813@gmail.com';
}
