import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../configs/app_config.dart';
import '../models/route_point.dart';
import '../providers/trip_provider.dart';
import '../widgets/point_tile.dart';
import 'place_search_screen.dart';

/// Màn hình chính: nhập điểm xuất phát, điểm kết thúc và các điểm dừng.
class TripEditorScreen extends StatelessWidget {
  const TripEditorScreen({super.key, required this.trip});

  final TripProvider trip;

  Future<RoutePoint?> _pick(BuildContext context, String title) =>
      PlaceSearchScreen.open(context, title: title);

  Future<void> _pickStart(BuildContext context) async {
    final p = await _pick(context, 'Điểm xuất phát');
    if (p != null) trip.setStart(p);
  }

  Future<void> _pickEnd(BuildContext context) async {
    final p = await _pick(context, 'Điểm kết thúc');
    if (p != null) trip.setEnd(p);
  }

  Future<void> _addStop(BuildContext context) async {
    if (trip.isFull) {
      _toast(context, 'Tối đa ${AppConfig.maxStops} điểm dừng cho một lộ trình.');
      return;
    }
    final p = await _pick(context, 'Thêm điểm dừng');
    if (p != null) trip.addStop(p);
  }

  Future<void> _editStop(BuildContext context, int index) async {
    final p = await _pick(context, 'Đổi điểm dừng ${index + 1}');
    if (p != null) trip.replaceStop(index, p);
  }

  void _toast(BuildContext context, String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: trip,
      builder: (context, _) {
        final stops = trip.stops;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Lộ trình tối ưu'),
            actions: [
              IconButton(
                tooltip: 'Xóa tất cả',
                icon: const Icon(Icons.delete_sweep_outlined),
                onPressed: trip.start == null && trip.end == null && stops.isEmpty
                    ? null
                    : trip.clear,
              ),
            ],
          ),
          body: Column(
            children: [
              if (!AppConfig.hasApiKey) const _MissingKeyBanner(),
              const Gap(8),
              PointTile(
                leading: const Icon(Icons.trip_origin, color: Colors.green),
                placeholder: 'Chọn điểm xuất phát',
                point: trip.start,
                onTap: () => _pickStart(context),
                onClear: () => trip.setStart(null),
              ),
              Row(
                children: [
                  const Gap(16),
                  TextButton.icon(
                    onPressed: trip.start == null && trip.end == null
                        ? null
                        : trip.swapStartEnd,
                    icon: const Icon(Icons.swap_vert),
                    label: const Text('Đổi đầu/cuối'),
                  ),
                  TextButton.icon(
                    onPressed: trip.start == null ? null : trip.useStartAsEnd,
                    icon: const Icon(Icons.replay),
                    label: const Text('Quay về điểm đầu'),
                  ),
                ],
              ),
              PointTile(
                leading: const Icon(Icons.flag, color: Colors.red),
                placeholder: 'Chọn điểm kết thúc',
                point: trip.end,
                onTap: () => _pickEnd(context),
                onClear: () => trip.setEnd(null),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                child: Row(
                  children: [
                    Text(
                      'Điểm dừng (${stops.length}/${AppConfig.maxStops})',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const Spacer(),
                    if (stops.length > 1)
                      Text(
                        'Giữ và kéo để sắp xếp',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                  ],
                ),
              ),
              Expanded(
                child: stops.isEmpty
                    ? const _EmptyStops()
                    : ReorderableListView.builder(
                        buildDefaultDragHandles: false,
                        padding: const EdgeInsets.only(bottom: 96),
                        itemCount: stops.length,
                        onReorder: trip.reorderStop,
                        itemBuilder: (context, i) {
                          final s = stops[i];
                          return PointTile(
                            key: ValueKey(s.id),
                            leading: CircleAvatar(
                              radius: 14,
                              child: Text('${i + 1}'),
                            ),
                            placeholder: '',
                            point: s,
                            onTap: () => _editStop(context, i),
                            onClear: () => trip.removeStop(i),
                            trailing: ReorderableDragStartListener(
                              index: i,
                              child: const Padding(
                                padding: EdgeInsets.all(8),
                                child: Icon(Icons.drag_handle),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: trip.isFull ? null : () => _addStop(context),
            icon: const Icon(Icons.add_location_alt_outlined),
            label: const Text('Thêm điểm dừng'),
          ),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: FilledButton.icon(
                // Bước 2 sẽ nối nút này với Google Routes API.
                onPressed: trip.isReady
                    ? () => _toast(context, 'Tính lộ trình sẽ có ở bước 2.')
                    : null,
                icon: const Icon(Icons.route),
                label: const Text('Tính lộ trình tối ưu'),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _EmptyStops extends StatelessWidget {
  const _EmptyStops();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Text(
          'Chưa có điểm dừng nào.\nBấm "Thêm điểm dừng" để bắt đầu.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ),
    );
  }
}

class _MissingKeyBanner extends StatelessWidget {
  const _MissingKeyBanner();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      color: cs.errorContainer,
      padding: const EdgeInsets.all(12),
      child: Text(
        'Chưa có Google API key. Chạy app với '
        '--dart-define=GOOGLE_MAPS_API_KEY=<key của bạn>.',
        style: TextStyle(color: cs.onErrorContainer),
      ),
    );
  }
}
