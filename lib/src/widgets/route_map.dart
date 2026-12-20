import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../models/optimized_route.dart';
import '../models/route_point.dart';
import '../theme/app_theme.dart';
import '../utils/marker_icons.dart';
import '../utils/polyline.dart';
import '../web/maps_loader.dart';

/// Bản đồ vẽ đường đi của lộ trình, đánh số các điểm theo thứ tự mới.
class RouteMap extends StatefulWidget {
  const RouteMap({super.key, required this.route});

  final OptimizedRoute route;

  @override
  State<RouteMap> createState() => _RouteMapState();
}

class _RouteMapState extends State<RouteMap> {
  late final Future<Set<Marker>> _ready = _prepare();
  late final List<LatLng> _path = _buildPath();
  GoogleMapController? _controller;
  Size? _lastSize;

  void _scheduleFit([Duration delay = const Duration(milliseconds: 200)]) {
    Future.delayed(delay, () {
      if (mounted) _fit();
    });
  }

  /// Vị trí ban đầu gần đúng (giữa lộ trình), phòng khi căn khung thất bại.
  CameraPosition _initialCamera() {
    final b = _bounds();
    final center = LatLng(
      (b.southwest.latitude + b.northeast.latitude) / 2,
      (b.southwest.longitude + b.northeast.longitude) / 2,
    );
    final span = math.max(
      (b.northeast.latitude - b.southwest.latitude).abs(),
      (b.northeast.longitude - b.southwest.longitude).abs(),
    );
    final zoom = span < 1e-4
        ? 15.0
        : (math.log(360 / span) / math.ln2 - 1).clamp(3.0, 15.0);
    return CameraPosition(target: center, zoom: zoom);
  }

  static const _startColor = AppColors.start;
  static const _endColor = AppColors.end;
  static const _stopColor = AppColors.stop;

  static LatLng _latLng(RoutePoint p) => LatLng(p.latitude, p.longitude);

  static bool _samePlace(RoutePoint a, RoutePoint b) =>
      (a.latitude - b.latitude).abs() < 1e-6 &&
      (a.longitude - b.longitude).abs() < 1e-6;

  List<LatLng> _buildPath() {
    final encoded = widget.route.encodedPolyline;
    if (encoded != null && encoded.isNotEmpty) {
      final decoded = decodePolyline(encoded);
      if (decoded.length >= 2) {
        return [for (final (lat, lng) in decoded) LatLng(lat, lng)];
      }
    }
    // Không có đường đi chi tiết: nối thẳng các điểm.
    return widget.route.points.map(_latLng).toList();
  }

  Future<Set<Marker>> _prepare() async {
    await ensureGoogleMapsLoaded();
    final points = widget.route.points;
    final last = points.length - 1;
    final roundTrip = _samePlace(points.first, points[last]);

    final markers = <Marker>{};
    for (var i = 0; i <= last; i++) {
      final p = points[i];
      final isStart = i == 0, isEnd = i == last;
      if (isEnd && roundTrip) continue; // trùng điểm đầu, đã vẽ
      final label = isStart ? 'Đ' : (isEnd ? 'C' : '$i');
      final color = isStart ? _startColor : (isEnd ? _endColor : _stopColor);
      final name = p.name.isEmpty ? p.address : p.name;
      final title = isStart
          ? (roundTrip ? 'Xuất phát & kết thúc: $name' : 'Xuất phát: $name')
          : isEnd
          ? 'Kết thúc: $name'
          : '$i. $name';

      BitmapDescriptor icon;
      try {
        icon = await circleMarker(label, color);
      } catch (_) {
        icon = BitmapDescriptor.defaultMarkerWithHue(
          isStart
              ? BitmapDescriptor.hueGreen
              : (isEnd ? BitmapDescriptor.hueRed : BitmapDescriptor.hueCyan),
        );
      }
      markers.add(
        Marker(
          markerId: MarkerId('p$i'),
          position: _latLng(p),
          icon: icon,
          anchor: const Offset(0.5, 0.5),
          zIndexInt: isStart || isEnd ? 2 : 1,
          infoWindow: InfoWindow(title: title, snippet: p.address),
        ),
      );
    }
    return markers;
  }

  LatLngBounds _bounds() {
    final all = [..._path, ...widget.route.points.map(_latLng)];
    var minLat = all.first.latitude, maxLat = minLat;
    var minLng = all.first.longitude, maxLng = minLng;
    for (final p in all) {
      minLat = math.min(minLat, p.latitude);
      maxLat = math.max(maxLat, p.latitude);
      minLng = math.min(minLng, p.longitude);
      maxLng = math.max(maxLng, p.longitude);
    }
    return LatLngBounds(
      southwest: LatLng(minLat, minLng),
      northeast: LatLng(maxLat, maxLng),
    );
  }

  Future<void> _fit() async {
    final c = _controller;
    if (c == null) return;
    final b = _bounds();
    final tiny =
        (b.northeast.latitude - b.southwest.latitude).abs() < 1e-4 &&
        (b.northeast.longitude - b.southwest.longitude).abs() < 1e-4;
    try {
      await c.animateCamera(
        tiny
            ? CameraUpdate.newLatLngZoom(b.northeast, 15)
            : CameraUpdate.newLatLngBounds(b, 48),
      );
    } catch (_) {
      // Bản đồ chưa có kích thước: bỏ qua, người dùng vẫn kéo/zoom được.
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Set<Marker>>(
      future: _ready,
      builder: (context, snap) {
        if (snap.hasError) {
          return _Message(
            icon: Icons.map_outlined,
            text: 'Không hiển thị được bản đồ.\n${snap.error}',
          );
        }
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        return LayoutBuilder(
          builder: (context, box) {
            // Kích thước bản đồ đổi (xoay máy, đổi cỡ cửa sổ): căn lại khung.
            final size = box.biggest;
            if (_lastSize != null && _lastSize != size) _scheduleFit();
            _lastSize = size;
            return Stack(
              children: [
                GoogleMap(
                  initialCameraPosition: _initialCamera(),
                  markers: snap.data!,
                  polylines: {
                    Polyline(
                      polylineId: const PolylineId('route'),
                      points: _path,
                      width: 5,
                      color: AppColors.primary,
                    ),
                  },
                  myLocationButtonEnabled: false,
                  mapToolbarEnabled: false,
                  zoomControlsEnabled: true,
                  onMapCreated: (c) {
                    _controller = c;
                    // Bản đồ có thể chưa có kích thước ngay: căn khung hai lần.
                    _scheduleFit(const Duration(milliseconds: 300));
                    _scheduleFit(const Duration(milliseconds: 1200));
                  },
                ),
                Positioned(
                  left: 12,
                  top: 12,
                  child: IconButton(
                    tooltip: 'Xem toàn bộ lộ trình',
                    onPressed: _fit,
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.surface,
                      foregroundColor: AppColors.ink,
                      side: const BorderSide(color: AppColors.border),
                      elevation: 2,
                      shadowColor: Colors.black26,
                    ),
                    icon: const Icon(Icons.zoom_out_map, size: 20),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      alignment: Alignment.center,
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 32),
          const SizedBox(height: 8),
          Text(text, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
