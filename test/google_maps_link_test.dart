import 'package:flutter_test/flutter_test.dart';
import 'package:lo_trinh_toi_uu/src/models/route_point.dart';
import 'package:lo_trinh_toi_uu/src/utils/google_maps_link.dart';

RoutePoint _p(int i) => RoutePoint(
  id: '$i',
  placeId: 'pid$i',
  name: 'Điểm $i',
  address: 'Địa chỉ $i',
  latitude: 10 + i / 100,
  longitude: 106 + i / 100,
);

void main() {
  test('một liên kết giữ đúng thứ tự điểm dừng', () {
    final points = [_p(0), _p(3), _p(1), _p(2), _p(9)];
    final parts = googleMapsLinks(points);
    expect(parts.length, 1);
    final q = parts.first.uri.queryParameters;
    expect(parts.first.uri.host, 'www.google.com');
    expect(parts.first.uri.path, '/maps/dir/');
    expect(q['api'], '1');
    expect(q['travelmode'], 'driving');
    expect(q['origin'], '10.0,106.0');
    expect(q['destination'], '10.09,106.09');
    expect(q['waypoints'], '10.03,106.03|10.01,106.01|10.02,106.02');
    expect(q['waypoint_place_ids'], 'pid3|pid1|pid2');
    expect(q['origin_place_id'], 'pid0');
    expect(q['destination_place_id'], 'pid9');
  });

  test('không có điểm dừng thì không gửi waypoints', () {
    final q = googleMapsLinks([_p(0), _p(1)]).single.uri.queryParameters;
    expect(q.containsKey('waypoints'), isFalse);
  });

  test('9 điểm dừng vẫn vừa một liên kết', () {
    final points = List.generate(11, _p); // đầu + 9 dừng + cuối
    expect(googleMapsLinks(points).length, 1);
  });

  test('lộ trình dài được chia thành các đoạn nối tiếp', () {
    final points = List.generate(27, _p); // đầu + 25 dừng + cuối
    final parts = googleMapsLinks(points);
    expect(parts.length, 3);
    expect(
      [for (final p in parts) (p.fromIndex, p.toIndex)],
      [(0, 10), (10, 20), (20, 26)],
    );
    for (final p in parts) {
      final w = p.uri.queryParameters['waypoints'];
      final count = w == null ? 0 : w.split('|').length;
      expect(count, lessThanOrEqualTo(mapsUrlMaxWaypoints));
      expect(count, p.toIndex - p.fromIndex - 1);
    }
  });

  test('ít hơn 2 điểm thì không có liên kết', () {
    expect(googleMapsLinks([_p(0)]), isEmpty);
  });
}
