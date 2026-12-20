import 'package:flutter_test/flutter_test.dart';
import 'package:lo_trinh_toi_uu/src/models/route_point.dart';
import 'package:lo_trinh_toi_uu/src/providers/trip_provider.dart';

RoutePoint _p(String id) => RoutePoint(
  id: id,
  placeId: 'place_$id',
  name: 'Điểm $id',
  address: 'Địa chỉ $id',
  latitude: 10,
  longitude: 106,
);

void main() {
  test('isReady cần điểm đầu, điểm cuối và ít nhất 1 điểm dừng', () {
    final t = TripProvider();
    expect(t.isReady, isFalse);
    t.setStart(_p('a'));
    t.setEnd(_p('b'));
    expect(t.isReady, isFalse);
    t.addStop(_p('c'));
    expect(t.isReady, isTrue);
  });

  test('moveStop dùng vị trí đích cuối cùng (onReorderItem)', () {
    final t = TripProvider()
      ..addStop(_p('1'))
      ..addStop(_p('2'))
      ..addStop(_p('3'));
    t.moveStop(0, 2); // kéo điểm 1 xuống cuối
    expect(t.stops.map((e) => e.id), ['2', '3', '1']);
    t.moveStop(2, 0); // kéo về đầu
    expect(t.stops.map((e) => e.id), ['1', '2', '3']);
    t.moveStop(1, 1); // thả lại chỗ cũ
    expect(t.stops.map((e) => e.id), ['1', '2', '3']);
  });

  test('swapStartEnd và useStartAsEnd', () {
    final t = TripProvider()
      ..setStart(_p('a'))
      ..setEnd(_p('b'));
    t.swapStartEnd();
    expect(t.start!.id, 'b');
    expect(t.end!.id, 'a');
    t.useStartAsEnd();
    expect(t.end!.id, 'b');
  });

  test('không thêm quá giới hạn điểm dừng', () {
    final t = TripProvider();
    for (var i = 0; i < 25; i++) {
      expect(t.addStop(_p('$i')), isTrue);
    }
    expect(t.addStop(_p('x')), isFalse);
    expect(t.stops.length, 25);
  });
}
