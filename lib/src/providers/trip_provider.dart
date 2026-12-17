import 'package:flutter/foundation.dart';

import '../configs/app_config.dart';
import '../models/route_point.dart';

/// Trạng thái chuyến đi: điểm đầu, điểm cuối và các điểm dừng.
class TripProvider extends ChangeNotifier {
  RoutePoint? _start;
  RoutePoint? _end;
  final List<RoutePoint> _stops = [];

  RoutePoint? get start => _start;
  RoutePoint? get end => _end;
  List<RoutePoint> get stops => List.unmodifiable(_stops);

  bool get isFull => _stops.length >= AppConfig.maxStops;

  /// Đủ dữ liệu để tính lộ trình: có điểm đầu, điểm cuối và ít nhất 1 điểm dừng.
  bool get isReady => _start != null && _end != null && _stops.isNotEmpty;

  void setStart(RoutePoint? point) {
    _start = point;
    notifyListeners();
  }

  void setEnd(RoutePoint? point) {
    _end = point;
    notifyListeners();
  }

  /// Đổi chỗ điểm đầu và điểm cuối.
  void swapStartEnd() {
    final tmp = _start;
    _start = _end;
    _end = tmp;
    notifyListeners();
  }

  /// Dùng điểm xuất phát làm điểm kết thúc (đi vòng về chỗ cũ).
  void useStartAsEnd() {
    final s = _start;
    if (s == null) return;
    _end = s;
    notifyListeners();
  }

  /// Thêm điểm dừng. Trả về false nếu đã đủ giới hạn.
  bool addStop(RoutePoint point) {
    if (isFull) return false;
    _stops.add(point);
    notifyListeners();
    return true;
  }

  void replaceStop(int index, RoutePoint point) {
    _stops[index] = point;
    notifyListeners();
  }

  void removeStop(int index) {
    _stops.removeAt(index);
    notifyListeners();
  }

  /// Dùng cho ReorderableListView (newIndex theo quy ước của Flutter).
  void reorderStop(int oldIndex, int newIndex) {
    if (newIndex > oldIndex) newIndex -= 1;
    final item = _stops.removeAt(oldIndex);
    _stops.insert(newIndex, item);
    notifyListeners();
  }

  void clear() {
    _start = null;
    _end = null;
    _stops.clear();
    notifyListeners();
  }
}
