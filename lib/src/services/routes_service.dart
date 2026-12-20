import 'dart:convert';

import 'package:http/http.dart' as http;

import '../configs/app_config.dart';
import '../models/optimized_route.dart';
import '../models/route_point.dart';

class RoutesException implements Exception {
  RoutesException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Gọi Google Routes API (`computeRoutes`) để tính lộ trình và
/// tự sắp xếp các điểm dừng theo thời gian di chuyển nhanh nhất.
class RoutesService {
  RoutesService({http.Client? client, String? apiKey})
    : _client = client ?? http.Client(),
      _apiKey = apiKey ?? AppConfig.googleApiKey;

  final http.Client _client;
  final String _apiKey;

  static final _endpoint = Uri.parse(
    'https://routes.googleapis.com/directions/v2:computeRoutes',
  );

  /// Chỉ xin các trường cần dùng để giảm chi phí.
  static const fieldMask =
      'routes.optimizedIntermediateWaypointIndex,'
      'routes.duration,'
      'routes.distanceMeters,'
      'routes.legs.duration,'
      'routes.legs.distanceMeters,'
      'routes.polyline.encodedPolyline';

  static Map<String, dynamic> _waypoint(RoutePoint p) => {
    'location': {
      'latLng': {'latitude': p.latitude, 'longitude': p.longitude},
    },
  };

  /// Tính lộ trình: giữ cố định [start], [end]; sắp xếp lại [stops].
  Future<OptimizedRoute> computeOptimizedRoute({
    required RoutePoint start,
    required RoutePoint end,
    required List<RoutePoint> stops,
  }) async {
    if (_apiKey.isEmpty) {
      throw RoutesException(
        'Chưa có API key. Chạy app với '
        '--dart-define=GOOGLE_MAPS_API_KEY=<key của bạn>.',
      );
    }
    if (stops.length > AppConfig.maxStops) {
      throw RoutesException(
        'Tối đa ${AppConfig.maxStops} điểm dừng cho một lộ trình.',
      );
    }

    final http.Response res;
    try {
      res = await _client.post(
        _endpoint,
        headers: {
          'Content-Type': 'application/json',
          'X-Goog-Api-Key': _apiKey,
          'X-Goog-FieldMask': fieldMask,
        },
        body: jsonEncode({
          'origin': _waypoint(start),
          'destination': _waypoint(end),
          'intermediates': stops.map(_waypoint).toList(),
          'travelMode': 'DRIVE',
          'routingPreference': 'TRAFFIC_AWARE',
          'optimizeWaypointOrder': stops.length > 1,
          'languageCode': AppConfig.languageCode,
          'regionCode': AppConfig.regionCode,
          'units': 'METRIC',
        }),
      );
    } on http.ClientException catch (e) {
      throw RoutesException('Không kết nối được tới Google: ${e.message}');
    }

    final body = res.body.isEmpty
        ? <String, dynamic>{}
        : jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    if (res.statusCode != 200) {
      final msg = (body['error'] as Map?)?['message'] as String?;
      throw RoutesException(
        'Google Routes báo lỗi (${res.statusCode})${msg != null ? ': $msg' : ''}',
      );
    }

    final routes = body['routes'] as List?;
    if (routes == null || routes.isEmpty) {
      throw RoutesException(
        'Không tìm được đường đi bằng ô tô giữa các điểm đã chọn.',
      );
    }
    final route = routes.first as Map<String, dynamic>;

    // Thứ tự mới của các điểm dừng. Nếu Google không trả về (hoặc dữ liệu
    // không hợp lệ) thì giữ nguyên thứ tự người dùng nhập.
    final order = parseOrder(
      route['optimizedIntermediateWaypointIndex'] as List?,
      stops.length,
    );
    final points = [start, for (final i in order) stops[i], end];

    final rawLegs = (route['legs'] as List?) ?? const [];
    if (rawLegs.length != points.length - 1) {
      throw RoutesException('Dữ liệu lộ trình trả về không đầy đủ.');
    }
    final legs = <RouteLeg>[
      for (var i = 0; i < rawLegs.length; i++)
        RouteLeg(
          from: points[i],
          to: points[i + 1],
          distanceMeters:
              ((rawLegs[i] as Map)['distanceMeters'] as num?)?.toInt() ?? 0,
          duration: parseDuration((rawLegs[i] as Map)['duration'] as String?),
        ),
    ];

    return OptimizedRoute(
      points: points,
      legs: legs,
      distanceMeters:
          (route['distanceMeters'] as num?)?.toInt() ??
          legs.fold(0, (s, l) => s + l.distanceMeters),
      duration: route['duration'] != null
          ? parseDuration(route['duration'] as String)
          : legs.fold(Duration.zero, (s, l) => s + l.duration),
      encodedPolyline:
          (route['polyline'] as Map?)?['encodedPolyline'] as String?,
    );
  }

  /// Đọc thứ tự tối ưu; trả về thứ tự gốc nếu không hợp lệ.
  static List<int> parseOrder(List? raw, int count) {
    final identity = List<int>.generate(count, (i) => i);
    if (raw == null || raw.length != count) return identity;
    final order = raw.map((e) => (e as num).toInt()).toList();
    final valid =
        order.toSet().length == count &&
        order.every((i) => i >= 0 && i < count);
    return valid ? order : identity;
  }

  /// Google trả thời lượng dạng "1234s" (có thể có phần thập phân).
  static Duration parseDuration(String? raw) {
    if (raw == null || !raw.endsWith('s')) return Duration.zero;
    final seconds = double.tryParse(raw.substring(0, raw.length - 1)) ?? 0;
    return Duration(milliseconds: (seconds * 1000).round());
  }

  void dispose() => _client.close();
}
