import 'route_point.dart';

/// Một chặng: đi từ [from] tới [to].
class RouteLeg {
  const RouteLeg({
    required this.from,
    required this.to,
    required this.distanceMeters,
    required this.duration,
  });

  final RoutePoint from;
  final RoutePoint to;
  final int distanceMeters;

  /// Thời gian di chuyển có tính tình trạng giao thông.
  final Duration duration;
}

/// Kết quả tính lộ trình tối ưu từ Routes API.
class OptimizedRoute {
  const OptimizedRoute({
    required this.points,
    required this.legs,
    required this.distanceMeters,
    required this.duration,
    this.encodedPolyline,
  });

  /// Toàn bộ điểm theo thứ tự đi: điểm đầu, các điểm dừng đã sắp xếp, điểm cuối.
  final List<RoutePoint> points;
  final List<RouteLeg> legs;
  final int distanceMeters;
  final Duration duration;

  /// Đường đi đã mã hóa (dùng để vẽ bản đồ ở bước 3).
  final String? encodedPolyline;

  /// Các điểm dừng (không gồm điểm đầu, điểm cuối) theo thứ tự mới.
  List<RoutePoint> get orderedStops =>
      points.length <= 2 ? const [] : points.sublist(1, points.length - 1);
}
