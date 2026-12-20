/// Giải mã chuỗi polyline của Google (Encoded Polyline Algorithm Format)
/// thành danh sách cặp (vĩ độ, kinh độ).
List<(double, double)> decodePolyline(String encoded) {
  final result = <(double, double)>[];
  var index = 0, lat = 0, lng = 0;

  int next() {
    var shift = 0, value = 0, b = 0;
    do {
      b = encoded.codeUnitAt(index++) - 63;
      value |= (b & 0x1f) << shift;
      shift += 5;
    } while (b >= 0x20 && index < encoded.length);
    // Không dùng `~(value >> 1)`: trên web, toán tử `~` trả về số 32-bit
    // không dấu (số dương rất lớn) thay vì số âm. `-(x + 1)` cho cùng kết quả
    // trên mọi nền tảng.
    return (value & 1) != 0 ? -((value >> 1) + 1) : value >> 1;
  }

  while (index < encoded.length) {
    lat += next();
    if (index >= encoded.length) break;
    lng += next();
    result.add((lat / 1e5, lng / 1e5));
  }
  return result;
}
