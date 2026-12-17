/// Một địa điểm trong lộ trình (điểm đầu, điểm cuối hoặc điểm dừng).
class RoutePoint {
  const RoutePoint({
    required this.id,
    required this.placeId,
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
  });

  /// Id nội bộ, duy nhất trong danh sách (dùng làm key khi kéo thả).
  final String id;

  /// Place id của Google.
  final String placeId;
  final String name;
  final String address;
  final double latitude;
  final double longitude;

  Map<String, dynamic> toJson() => {
        'id': id,
        'placeId': placeId,
        'name': name,
        'address': address,
        'latitude': latitude,
        'longitude': longitude,
      };

  factory RoutePoint.fromJson(Map<String, dynamic> json) => RoutePoint(
        id: json['id'] as String,
        placeId: json['placeId'] as String,
        name: json['name'] as String,
        address: json['address'] as String,
        latitude: (json['latitude'] as num).toDouble(),
        longitude: (json['longitude'] as num).toDouble(),
      );
}
