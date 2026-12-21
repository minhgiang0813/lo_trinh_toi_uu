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
  static const String appVersion = '1.0.0';

  static const String authorName = 'Minh Giang';
  static const String authorEmail = 'minhgiang0813@gmail.com';
}
