import 'package:flutter_test/flutter_test.dart';
import 'package:lo_trinh_toi_uu/src/utils/polyline.dart';

void main() {
  test('giải mã ví dụ trong tài liệu của Google', () {
    final pts = decodePolyline('_p~iF~ps|U_ulLnnqC_mqNvxq`@');
    expect(pts.length, 3);
    expect(pts[0].$1, closeTo(38.5, 1e-9));
    expect(pts[0].$2, closeTo(-120.2, 1e-9));
    expect(pts[1].$1, closeTo(40.7, 1e-9));
    expect(pts[1].$2, closeTo(-120.95, 1e-9));
    expect(pts[2].$1, closeTo(43.252, 1e-9));
    expect(pts[2].$2, closeTo(-126.453, 1e-9));
  });

  test('tọa độ đi về hướng Nam/Tây (số âm) giữ đúng giá trị', () {
    // Hai điểm ở Việt Nam, điểm sau nằm phía Tây Nam điểm trước.
    final pts = decodePolyline('_xa_A_malSvQvQ');
    expect(pts.length, 2);
    for (final (lat, lng) in pts) {
      expect(lat, inInclusiveRange(10, 11));
      expect(lng, inInclusiveRange(106, 108));
    }
    expect(pts[1].$1, lessThan(pts[0].$1));
    expect(pts[1].$2, lessThan(pts[0].$2));
  });

  test('chuỗi rỗng trả về danh sách rỗng', () {
    expect(decodePolyline(''), isEmpty);
  });
}
