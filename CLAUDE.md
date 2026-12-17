# Lộ trình tối ưu

App Flutter: nhập nhiều địa chỉ, giữ cố định điểm đầu và điểm cuối, tự sắp xếp các điểm dừng ở giữa theo thời gian di chuyển nhanh nhất.

## Bối cảnh

- Người dùng: cá nhân, bạn bè, người quen. Dùng để lên kế hoạch đi công tác và du lịch.
- Tiêu chí tối ưu: thời gian di chuyển nhanh nhất. Không có ràng buộc khác (không khung giờ, không thứ tự bắt buộc).
- Nền tảng: Android, iOS và web.
- Dịch vụ bản đồ: Google (Places API, Routes API, Maps SDK đã bật trên key).
- Trả lời người dùng bằng tiếng Việt.

## Kế hoạch 4 bước

1. **Xong:** Màn hình nhập điểm đầu, điểm cuối, điểm dừng (thêm, sửa, xóa, kéo thả, tối đa 25 điểm). Gợi ý địa chỉ bằng Places API (New).
2. **Tiếp theo:** Tính lộ trình bằng Google Routes API `computeRoutes` với `optimizeWaypointOrder: true`, `travelMode: DRIVE`, `routingPreference: TRAFFIC_AWARE`. Hiển thị thứ tự mới, thời gian và quãng đường từng chặng. Nối vào nút "Tính lộ trình tối ưu" (hiện chỉ hiện SnackBar) trong `trip_editor_screen.dart`.
3. Vẽ lộ trình lên bản đồ (`google_maps_flutter`), đánh số các điểm, nút "Mở trong Google Maps" để dẫn đường.
4. Lưu chuyến đi trên máy, xử lý lỗi (mất mạng, không tìm thấy địa chỉ), giới hạn API key theo app và tên miền web.

## Cấu trúc code

```
lib/
  main.dart
  src/
    app.dart                         MaterialApp, giữ TripProvider
    configs/app_config.dart          API key (dart-define), ngôn ngữ, maxStops = 25
    models/route_point.dart          Một địa điểm: placeId, tên, địa chỉ, lat/lng
    models/place_suggestion.dart     Gợi ý từ Autocomplete
    providers/trip_provider.dart     ChangeNotifier: start, end, stops
    services/places_service.dart     REST tới places.googleapis.com/v1 (autocomplete, place details, session token)
    screens/trip_editor_screen.dart  Màn hình chính
    screens/place_search_screen.dart Màn hình tìm địa chỉ, trả về RoutePoint
    widgets/point_tile.dart          Ô hiển thị một điểm
test/trip_provider_test.dart
```

## Quy ước

- Quản lý trạng thái: `ChangeNotifier` + `ListenableBuilder`, không dùng gói `provider`.
- Gọi Google qua REST bằng gói `http`, header `X-Goog-Api-Key` và `X-Goog-FieldMask`. Chỉ xin đúng các trường cần dùng để giảm chi phí.
- Văn bản giao diện bằng tiếng Việt.
- Lớp service mới đặt trong `lib/src/services/`, nhận `http.Client` qua constructor để dễ test.

## API key

- Không ghi key vào code Dart hay commit lên git.
- Chạy: copy `env.example.json` thành `env.json` (đã có trong `.gitignore`), rồi `flutter run --dart-define-from-file=env.json`.
- `android/app/src/main/AndroidManifest.xml` đang chứa key thật cho Maps SDK. Không commit file này lên repo công khai.

## Lệnh thường dùng

```
flutter pub get
flutter analyze
flutter test
flutter run --dart-define-from-file=env.json
flutter run -d chrome --dart-define-from-file=env.json
```

## Cần kiểm tra

- Bản web: chưa xác nhận Places API (New) và Routes API gọi trực tiếp từ trình duyệt có bị lỗi CORS không. Nếu có, cần một proxy nhỏ hoặc dùng Maps JavaScript API cho web.
