import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lo_trinh_toi_uu/src/models/route_point.dart';
import 'package:lo_trinh_toi_uu/src/services/routes_service.dart';
import 'package:lo_trinh_toi_uu/src/utils/format.dart';

RoutePoint _p(String id, double lat) => RoutePoint(
  id: id,
  placeId: 'place_$id',
  name: 'Điểm $id',
  address: 'Địa chỉ $id',
  latitude: lat,
  longitude: 106,
);

void main() {
  final start = _p('S', 10.0);
  final end = _p('E', 10.9);
  final stops = [_p('A', 10.1), _p('B', 10.2), _p('C', 10.3)];

  test('gửi đúng request và sắp xếp điểm dừng theo kết quả', () async {
    late http.Request sent;
    final client = MockClient((req) async {
      sent = req;
      return http.Response(
        jsonEncode({
          'routes': [
            {
              'optimizedIntermediateWaypointIndex': [2, 0, 1],
              'distanceMeters': 4000,
              'duration': '3600s',
              'polyline': {'encodedPolyline': 'abc'},
              'legs': [
                {'distanceMeters': 1000, 'duration': '600s'},
                {'distanceMeters': 1000, 'duration': '900s'},
                {'distanceMeters': 1000, 'duration': '1200s'},
                {'distanceMeters': 1000, 'duration': '900.5s'},
              ],
            },
          ],
        }),
        200,
      );
    });

    final service = RoutesService(client: client, apiKey: 'test');
    final route = await service.computeOptimizedRoute(
      start: start,
      end: end,
      stops: stops,
    );

    expect(sent.headers['X-Goog-Api-Key'], 'test');
    expect(sent.headers['X-Goog-FieldMask'], RoutesService.fieldMask);
    final body = jsonDecode(sent.body) as Map<String, dynamic>;
    expect(body['optimizeWaypointOrder'], isTrue);
    expect(body['travelMode'], 'DRIVE');
    expect(body['routingPreference'], 'TRAFFIC_AWARE');
    expect((body['intermediates'] as List).length, 3);

    expect(route.points.map((e) => e.id), ['S', 'C', 'A', 'B', 'E']);
    expect(route.orderedStops.map((e) => e.id), ['C', 'A', 'B']);
    expect(route.legs.length, 4);
    expect(route.legs[1].from.id, 'C');
    expect(route.legs[1].to.id, 'A');
    expect(route.legs[3].duration, const Duration(milliseconds: 900500));
    expect(route.duration, const Duration(hours: 1));
    expect(route.distanceMeters, 4000);
    expect(route.encodedPolyline, 'abc');
  });

  test('báo lỗi khi Google không tìm được đường', () async {
    final client = MockClient((_) async => http.Response('{}', 200));
    final service = RoutesService(client: client, apiKey: 'test');
    expect(
      service.computeOptimizedRoute(start: start, end: end, stops: stops),
      throwsA(isA<RoutesException>()),
    );
  });

  test('báo lỗi kèm thông điệp từ Google', () async {
    final client = MockClient(
      (_) async => http.Response(
        jsonEncode({
          'error': {'message': 'API key not valid'},
        }),
        400,
      ),
    );
    final service = RoutesService(client: client, apiKey: 'test');
    expect(
      service.computeOptimizedRoute(start: start, end: end, stops: stops),
      throwsA(
        isA<RoutesException>().having(
          (e) => e.message,
          'message',
          contains('API key not valid'),
        ),
      ),
    );
  });

  test('parseOrder giữ thứ tự gốc khi dữ liệu không hợp lệ', () {
    expect(RoutesService.parseOrder(null, 3), [0, 1, 2]);
    expect(RoutesService.parseOrder([-1], 1), [0]);
    expect(RoutesService.parseOrder([0, 0, 1], 3), [0, 1, 2]);
    expect(RoutesService.parseOrder([1, 0], 2), [1, 0]);
  });

  test('định dạng thời gian và quãng đường', () {
    expect(formatDuration(const Duration(seconds: 20)), 'dưới 1 phút');
    expect(formatDuration(const Duration(minutes: 45)), '45 phút');
    expect(formatDuration(const Duration(minutes: 125)), '2 giờ 5 phút');
    expect(formatDistance(850), '850 m');
    expect(formatDistance(12345), '12,3 km');
    expect(formatDistance(152000), '152 km');
  });
}
