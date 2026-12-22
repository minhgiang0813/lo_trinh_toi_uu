# Lộ trình tối ưu

App Flutter: nhập nhiều địa chỉ, giữ cố định điểm đầu và điểm cuối, tự sắp xếp các điểm dừng ở giữa theo thời gian di chuyển nhanh nhất.

## Bối cảnh

- Tác giả: Minh Giang (minhgiang0813@gmail.com), hiển thị ở mục "Giới thiệu" trong app và thẻ `<meta name="author">` của bản web.

- Người dùng: cá nhân, bạn bè, người quen. Dùng để lên kế hoạch đi công tác và du lịch.
- Tiêu chí tối ưu: thời gian di chuyển nhanh nhất. Không có ràng buộc khác (không khung giờ, không thứ tự bắt buộc).
- Nền tảng: Android, iOS và web.
- Dịch vụ bản đồ: Google (Places API, Routes API, Maps SDK đã bật trên key).
- Trả lời người dùng bằng tiếng Việt.

## Kế hoạch 4 bước

1. **Xong:** Màn hình nhập điểm đầu, điểm cuối, điểm dừng (thêm, sửa, xóa, kéo thả, tối đa 25 điểm). Gợi ý địa chỉ bằng Places API (New).
2. **Xong:** Tính lộ trình bằng Google Routes API `computeRoutes` với `optimizeWaypointOrder: true`, `travelMode: DRIVE`, `routingPreference: TRAFFIC_AWARE`. Hiển thị thứ tự mới, thời gian và quãng đường từng chặng. Nút "Tính lộ trình tối ưu" mở `RouteResultScreen`, có nút áp dụng thứ tự mới vào danh sách.
3. **Đang làm:** Đã vẽ lộ trình lên bản đồ ở `RouteResultScreen` (`google_maps_flutter`, giải mã `OptimizedRoute.encodedPolyline`, marker đánh số: Đ = xuất phát, C = kết thúc). Nút dưới cùng trang kết quả mở Google Maps theo thứ tự mới (`utils/google_maps_link.dart`, `url_launcher`; quá 9 điểm dừng thì chia nhiều liên kết) và áp dụng thứ tự vào danh sách. Còn lại: cấu hình key Maps SDK cho iOS (`AppDelegate`), thay key mới vào AndroidManifest.
4. Lưu chuyến đi trên máy, xử lý lỗi (mất mạng, không tìm thấy địa chỉ), giới hạn API key theo app và tên miền web.

## Cấu trúc code

```
lib/
  main.dart
  src/
    app.dart                         MaterialApp, giữ TripProvider
    theme/app_theme.dart             AppColors (màu chung cho danh sách và marker) + ThemeData tối giản
    configs/app_config.dart          API key (dart-define), ngôn ngữ, maxStops = 25, tên app/phiên bản/tác giả
    models/route_point.dart          Một địa điểm: placeId, tên, địa chỉ, lat/lng
    models/place_suggestion.dart     Gợi ý từ Autocomplete
    models/optimized_route.dart      Kết quả Routes API: thứ tự điểm, chặng, tổng, polyline
    providers/trip_provider.dart     ChangeNotifier: start, end, stops
    services/places_service.dart     REST tới places.googleapis.com/v1 (autocomplete, place details, session token)
    services/routes_service.dart     REST tới routes.googleapis.com computeRoutes (tối ưu thứ tự điểm dừng)
    services/analytics_service.dart  Firebase Analytics: đếm người dùng và lượt sử dụng (không làm gì nếu chưa cấu hình)
    utils/format.dart                Định dạng thời gian, quãng đường
    utils/polyline.dart              Giải mã encoded polyline
    utils/marker_icons.dart          Vẽ icon marker tròn có số
    utils/google_maps_link.dart      Tạo liên kết Google Maps (giữ thứ tự, chia đoạn ≤ 9 điểm dừng)
    screens/splash_screen.dart       Màn hình chào 1 giây: logo, tên app, tác giả, phiên bản
    screens/trip_editor_screen.dart  Màn hình chính
    screens/place_search_screen.dart Màn hình tìm địa chỉ, trả về RoutePoint
    screens/route_result_screen.dart Kết quả: thứ tự mới, thời gian/quãng đường từng chặng
    widgets/point_tile.dart          Thẻ một điểm dừng (số, tên, địa chỉ, xóa, tay kéo)
    widgets/endpoints_card.dart      Thẻ gộp điểm xuất phát/kết thúc + nút đổi chỗ
    widgets/route_badges.dart        Ký hiệu xuất phát/điểm dừng/kết thúc, đường chấm nối
    widgets/about_sheet.dart         Bảng "Giới thiệu": tên app, phiên bản, tác giả, email (mailto)
    widgets/route_map.dart           Bản đồ: đường đi + marker đánh số, nút xem toàn bộ
    web/maps_loader*.dart            Bản web: chèn script Maps JavaScript API với key từ dart-define (import có điều kiện)
tool/make_icon.py                  Vẽ biểu tượng app pixel art, xuất assets/icon
test/trip_provider_test.dart
test/routes_service_test.dart
test/polyline_test.dart
test/google_maps_link_test.dart
test/splash_screen_test.dart
test/app_config_test.dart        AppConfig.appVersion phải khớp version trong pubspec
```

## Quy ước

- Quản lý trạng thái: `ChangeNotifier` + `ListenableBuilder`, không dùng gói `provider`.
- Gọi Google qua REST bằng gói `http`, header `X-Goog-Api-Key` và `X-Goog-FieldMask`. Chỉ xin đúng các trường cần dùng để giảm chi phí.
- Văn bản giao diện bằng tiếng Việt.
- Import Material bằng `package:material_ui/material_ui.dart` (gói `material_ui`), không dùng `package:flutter/material.dart` (deprecated từ Flutter 3.47). Không trộn hai loại import: các lớp như `TextTheme`, `ThemeData` của hai thư viện là khác kiểu.
- Giao diện: tối giản, nền `AppColors.background`, thẻ trắng viền mảnh (không đổ bóng), một màu nhấn `AppColors.primary`. Dùng màu/ký hiệu trong `theme/app_theme.dart` và `widgets/route_badges.dart`, không đặt màu cứng trong màn hình. Nội dung màn hình chính giới hạn rộng 640 cho web.
- Font Be Vietnam Pro đóng gói trong `assets/fonts` (400/500/600/700, khai báo ở pubspec). Không dùng gói `google_fonts`: nó đăng ký mỗi độ đậm thành một họ font riêng nên `copyWith(fontWeight: ...)` ra chữ đậm giả; bản 9 còn dùng `material_ui`, không khớp kiểu với `flutter/material`.
- Lớp service mới đặt trong `lib/src/services/`, nhận `http.Client` qua constructor để dễ test.

## API key

- Không ghi key vào code Dart hay commit lên git.
- Chạy: copy `env.example.json` thành `env.json` (đã có trong `.gitignore`), rồi `flutter run --dart-define-from-file=env.json`.
- Android: key Maps SDK đặt trong `android/local.properties` (đã gitignore) dạng `MAPS_API_KEY=AIza...`; `app/build.gradle.kts` đưa vào manifest qua `manifestPlaceholders`, `AndroidManifest.xml` chỉ có `${MAPS_API_KEY}` nên commit được. Máy mới phải tự thêm dòng này vào `local.properties`.
- Repo GitHub đang công khai. Key cũ từng nằm trong manifest ở commit `d199b35` (đã lộ): cần xóa/tạo lại key đó trên Google Cloud Console.

## Thống kê người dùng (Firebase Analytics)

- Dự án Firebase: `lo-trinh-toi-uu`, đã đăng ký app Android và web. Máy mới lấy lại cấu hình bằng `npx -y firebase-tools apps:sdkconfig ANDROID` (hoặc `WEB`) `--project lo-trinh-toi-uu`.
- Firebase tự đếm người dùng, người dùng mới, phiên. App gửi thêm `route_optimized` và `google_maps_opened`, chỉ kèm `stop_count`. Không gửi tên địa điểm, địa chỉ, tọa độ.
- Chỉ ghi nhận ở bản release (debug/profile tắt trong `AnalyticsService` và manifest tương ứng).
- Android: cần `android/app/google-services.json` (app `com.lotrinhtoiuu.app`, đã gitignore). Thiếu file thì vẫn build được nhưng không thống kê: kiểm tra file này trước khi phát hành APK.
- Web: các biến `FIREBASE_*` trong `env.web.json` (mẫu ở `env.example.json`).
- iOS: chưa cấu hình (cần `GoogleService-Info.plist`, đổi bundle id khỏi `com.example`, kiểm tra iOS tối thiểu mà Firebase yêu cầu; project đang để 13.0).

## Lệnh thường dùng

```
flutter pub get
flutter analyze
flutter test
flutter run --dart-define-from-file=env.json
flutter run -d chrome --dart-define-from-file=env.json
```

## Cần kiểm tra

- Bản web: đã kiểm tra (2026-12-20) preflight CORS của places.googleapis.com và routes.googleapis.com đều trả về `Access-Control-Allow-Origin` cho localhost, cho phép header `x-goog-api-key`, `x-goog-fieldmask`. Không cần proxy. Nếu web báo lỗi 403 thì nhiều khả năng key đang bị giới hạn chỉ cho app Android: cần thêm giới hạn theo tên miền (HTTP referrer) hoặc dùng key riêng cho web.
- Chạy web cần `flutter config --enable-web` (đã bật trên máy này). Dùng `--web-port=5000` để cổng cố định, tiện giới hạn key theo `http://localhost:5000/*`.
- Bản đồ trên web cần bật **Maps JavaScript API** cho key. Key không ghi vào `web/index.html`; `maps_loader_web.dart` chèn script lúc mở trang kết quả.
- Android build: Gradle 9.5.0, AGP 9.3.1, Kotlin 2.4.20, Java 17 (theo template Flutter 3.50). `android/gradle.properties` có `kotlin.incremental=false` vì project ở ổ D: còn pub cache ở ổ C: làm Kotlin lỗi "Could not close incremental caches". Đã build được `flutter build apk --debug` (2026-12-20); chưa chạy thử trên máy/emulator Android.

## Phát hành APK (gửi người thân)

- App id `com.lotrinhtoiuu.app`, tên hiển thị "Lộ trình tối ưu". Không đổi app id nữa (đổi là thành app khác, không cập nhật đè được).
- Mỗi lần phát hành: tăng `version` trong pubspec (cả số sau dấu `+`) và `AppConfig.appVersion` (test kiểm tra hai giá trị khớp nhau), rồi `flutter build apk --release --dart-define-from-file=env.json`, chép `build/app/outputs/flutter-apk/app-release.apk` thành `dist/LoTrinhToiUu-<version>.apk` (`dist/` đã gitignore).
- Ký bằng `android/app/upload-keystore.jks` + mật khẩu trong `android/key.properties` (không commit). Phải sao lưu cả hai: mất là không phát hành được bản cập nhật cài đè. SHA-1 khóa release: `12:30:63:84:3E:2E:50:BF:BD:00:F9:8F:AB:A5:3E:3C:5E:02:CD:47`.
- `lint { checkReleaseBuilds = false }` trong app/build.gradle.kts vì lint AGP 9.3 crash khi phân tích google_maps_flutter_android.
- APK chứa key Places/Routes (từ env.json) và key Maps SDK: ai có file APK đều trích được. Giới hạn key theo API và đặt hạn mức trên Cloud Console.
- Máy Xiaomi của chủ dự án không cài qua USB được (chưa bật "Cài đặt qua USB"): `adb push` APK vào `/sdcard/Download` rồi cài tay. Trong Git Bash phải `export MSYS_NO_PATHCONV=1` trước lệnh adb có đường dẫn `/sdcard/...`.
- Biểu tượng: pixel art 8-bit (lưới 32x32) vẽ bằng `tool/make_icon.py` (Python thuần, không cần Pillow). Sửa script, chạy `python tool/make_icon.py` (sinh icon.png, icon_background.png = cảnh + xe, icon_foreground.png = ghim đỏ, cũng là icon đơn sắc, và các file .svg; script in khoảng cách để kiểm tra vùng an toàn adaptive icon), rồi `dart run flutter_launcher_icons`. Không sửa tay các PNG/SVG trong `assets/icon`.
