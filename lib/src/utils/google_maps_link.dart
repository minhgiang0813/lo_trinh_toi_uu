import '../models/route_point.dart';

/// Một liên kết Google Maps cho một đoạn của lộ trình.
class MapsLinkPart {
  const MapsLinkPart({
    required this.uri,
    required this.fromIndex,
    required this.toIndex,
  });

  final Uri uri;

  /// Vị trí (trong danh sách điểm đầy đủ) của điểm đầu và điểm cuối đoạn này.
  final int fromIndex;
  final int toIndex;
}

/// Google Maps URLs giữ nguyên thứ tự điểm dừng, nhưng chỉ nhận tối đa
/// 9 điểm dừng trong một liên kết.
const int mapsUrlMaxWaypoints = 9;

String _coord(RoutePoint p) => '${p.latitude},${p.longitude}';

/// Tạo liên kết chỉ đường (ô tô) đi qua [points] theo đúng thứ tự.
///
/// Lộ trình dài hơn giới hạn được chia thành nhiều đoạn nối tiếp: điểm cuối
/// của đoạn trước là điểm đầu của đoạn sau.
List<MapsLinkPart> googleMapsLinks(List<RoutePoint> points) {
  if (points.length < 2) return const [];
  const perPart = mapsUrlMaxWaypoints + 1; // số chặng tối đa mỗi liên kết
  final parts = <MapsLinkPart>[];
  for (var from = 0; from < points.length - 1; from += perPart) {
    final to = (from + perPart).clamp(0, points.length - 1);
    final origin = points[from];
    final destination = points[to];
    final waypoints = points.sublist(from + 1, to);
    final params = <String, String>{
      'api': '1',
      'origin': _coord(origin),
      'destination': _coord(destination),
      'travelmode': 'driving',
      if (origin.placeId.isNotEmpty) 'origin_place_id': origin.placeId,
      if (destination.placeId.isNotEmpty)
        'destination_place_id': destination.placeId,
      if (waypoints.isNotEmpty) 'waypoints': waypoints.map(_coord).join('|'),
      // Chỉ gửi place id của điểm dừng khi điểm nào cũng có, để khớp thứ tự.
      if (waypoints.isNotEmpty && waypoints.every((w) => w.placeId.isNotEmpty))
        'waypoint_place_ids': waypoints.map((w) => w.placeId).join('|'),
    };
    parts.add(
      MapsLinkPart(
        uri: Uri.https('www.google.com', '/maps/dir/', params),
        fromIndex: from,
        toIndex: to,
      ),
    );
  }
  return parts;
}
