import 'package:material_ui/material_ui.dart';
import 'package:gap/gap.dart';

import '../configs/app_config.dart';
import '../models/route_point.dart';
import '../providers/trip_provider.dart';
import '../services/analytics_service.dart';
import '../services/routes_service.dart';
import '../theme/app_theme.dart';
import '../widgets/about_sheet.dart';
import '../widgets/endpoints_card.dart';
import '../widgets/point_tile.dart';
import '../widgets/route_badges.dart';
import 'place_search_screen.dart';
import 'route_result_screen.dart';

/// Bề rộng tối đa của nội dung, để trên màn hình rộng (web) không bị kéo dãn.
const double _maxContentWidth = 640;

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
      _toast(
        context,
        'Tối đa ${AppConfig.maxStops} điểm dừng cho một lộ trình.',
      );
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
        final hasAnything =
            trip.start != null || trip.end != null || stops.isNotEmpty;
        return Scaffold(
          appBar: AppBar(
            toolbarHeight: 64,
            titleSpacing: 20,
            title: const Text('Lộ trình tối ưu'),
            actions: [
              if (hasAnything)
                TextButton(onPressed: trip.clear, child: const Text('Làm mới')),
              IconButton(
                tooltip: 'Giới thiệu',
                onPressed: () => AboutSheet.show(context),
                icon: const Icon(Icons.info_outline),
              ),
              const Gap(8),
            ],
          ),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _maxContentWidth),
              child: ReorderableListView.builder(
                buildDefaultDragHandles: false,
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                header: _Header(
                  trip: trip,
                  onPickStart: () => _pickStart(context),
                  onPickEnd: () => _pickEnd(context),
                  onAddStop: () => _addStop(context),
                ),
                footer: stops.isEmpty
                    ? null
                    : _AddStopButton(
                        full: trip.isFull,
                        onPressed: () => _addStop(context),
                      ),
                itemCount: stops.length,
                onReorderItem: trip.moveStop,
                proxyDecorator: (child, _, animation) => Material(
                  color: Colors.transparent,
                  elevation: 6,
                  shadowColor: Colors.black26,
                  borderRadius: BorderRadius.circular(AppTheme.radius),
                  child: child,
                ),
                itemBuilder: (context, i) {
                  final s = stops[i];
                  return Padding(
                    key: ValueKey(s.id),
                    padding: const EdgeInsets.only(bottom: 8),
                    child: PointTile(
                      leading: NumberBadge(i + 1),
                      point: s,
                      onTap: () => _editStop(context, i),
                      onClear: () => trip.removeStop(i),
                      trailing: ReorderableDragStartListener(
                        index: i,
                        child: const MouseRegion(
                          cursor: SystemMouseCursors.grab,
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(4, 8, 10, 8),
                            child: Icon(
                              Icons.drag_indicator,
                              color: AppColors.faint,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          bottomNavigationBar: _BottomBar(trip: trip),
        );
      },
    );
  }
}

/// Phần đầu danh sách: điểm đầu/cuối và tiêu đề mục điểm dừng.
class _Header extends StatelessWidget {
  const _Header({
    required this.trip,
    required this.onPickStart,
    required this.onPickEnd,
    required this.onAddStop,
  });

  final TripProvider trip;
  final VoidCallback onPickStart;
  final VoidCallback onPickEnd;
  final VoidCallback onAddStop;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final stops = trip.stops;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!AppConfig.hasApiKey) ...[const _MissingKeyBanner(), const Gap(12)],
        EndpointsCard(
          start: trip.start,
          end: trip.end,
          onPickStart: onPickStart,
          onPickEnd: onPickEnd,
          onClearStart: () => trip.setStart(null),
          onClearEnd: () => trip.setEnd(null),
          onSwap: trip.start == null && trip.end == null
              ? null
              : trip.swapStartEnd,
        ),
        const Gap(4),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: trip.start == null ? null : trip.useStartAsEnd,
            icon: const Icon(Icons.u_turn_left, size: 18),
            label: const Text('Quay về điểm xuất phát'),
          ),
        ),
        const Gap(16),
        Row(
          children: [
            Text('Điểm dừng', style: theme.textTheme.titleMedium),
            const Gap(8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: trip.isFull
                    ? AppColors.danger.withValues(alpha: 0.1)
                    : const Color(0xFFEDEFF2),
                borderRadius: BorderRadius.circular(99),
              ),
              child: Text(
                '${stops.length}/${AppConfig.maxStops}',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: trip.isFull ? AppColors.danger : AppColors.muted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const Spacer(),
            if (stops.length > 1)
              Text('Kéo để sắp xếp', style: theme.textTheme.bodySmall),
          ],
        ),
        const Gap(2),
        Text(
          trip.isFull
              ? 'Đã đủ tối đa ${AppConfig.maxStops} điểm dừng.'
              : 'Tối đa ${AppConfig.maxStops} điểm dừng, '
                    'không tính điểm xuất phát và kết thúc.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: trip.isFull ? AppColors.danger : null,
          ),
        ),
        const Gap(12),
        if (stops.isEmpty) _EmptyStops(onAdd: onAddStop),
      ],
    );
  }
}

class _AddStopButton extends StatelessWidget {
  const _AddStopButton({required this.full, required this.onPressed});

  final bool full;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: full ? null : onPressed,
      style: OutlinedButton.styleFrom(foregroundColor: AppColors.primary),
      icon: const Icon(Icons.add, size: 20),
      label: const Text('Thêm điểm dừng'),
    );
  }
}

class _EmptyStops extends StatelessWidget {
  const _EmptyStops({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: InkWell(
        onTap: onAdd,
        borderRadius: BorderRadius.circular(AppTheme.radius),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
          child: Column(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: const BoxDecoration(
                  color: AppColors.primarySoft,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.add_location_alt_outlined,
                  color: AppColors.primary,
                ),
              ),
              const Gap(12),
              Text(
                'Thêm điểm dừng đầu tiên',
                style: theme.textTheme.titleSmall,
              ),
              const Gap(4),
              Text(
                'App sẽ tự sắp xếp thứ tự để đi nhanh nhất.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Thanh dưới cùng: gợi ý còn thiếu gì và nút tính lộ trình.
class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.trip});

  final TripProvider trip;

  String? _hint() {
    if (trip.start == null) return 'Chọn điểm xuất phát để bắt đầu';
    if (trip.end == null) return 'Chọn điểm kết thúc';
    if (trip.stops.isEmpty) return 'Thêm ít nhất 1 điểm dừng';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final hint = _hint();
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _maxContentWidth),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (hint != null) ...[
                    Text(hint, style: Theme.of(context).textTheme.bodySmall),
                    const Gap(8),
                  ],
                  _ComputeRouteButton(trip: trip),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Nút gọi Routes API, hiện vòng xoay khi đang tính rồi mở màn hình kết quả.
class _ComputeRouteButton extends StatefulWidget {
  const _ComputeRouteButton({required this.trip});

  final TripProvider trip;

  @override
  State<_ComputeRouteButton> createState() => _ComputeRouteButtonState();
}

class _ComputeRouteButtonState extends State<_ComputeRouteButton> {
  final RoutesService _service = RoutesService();
  bool _loading = false;

  @override
  void dispose() {
    _service.dispose();
    super.dispose();
  }

  Future<void> _compute() async {
    final trip = widget.trip;
    final start = trip.start, end = trip.end;
    if (start == null || end == null) return;
    final stops = trip.stops;

    setState(() => _loading = true);
    try {
      final route = await _service.computeOptimizedRoute(
        start: start,
        end: end,
        stops: stops,
      );
      AnalyticsService.instance.routeOptimized(stopCount: stops.length);
      if (!mounted) return;
      setState(() => _loading = false);
      final apply = await RouteResultScreen.open(context, route);
      // Chỉ áp dụng nếu danh sách không bị đổi trong lúc chờ.
      if (apply == true &&
          identical(trip.start, start) &&
          identical(trip.end, end) &&
          _sameStops(trip.stops, stops)) {
        trip.setStops(route.orderedStops);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              e is RoutesException
                  ? e.message
                  : 'Không tính được lộ trình. Kiểm tra kết nối mạng và thử lại.',
            ),
          ),
        );
    }
  }

  static bool _sameStops(List<RoutePoint> a, List<RoutePoint> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i].id != b[i].id) return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      onPressed: widget.trip.isReady && !_loading ? _compute : null,
      icon: _loading
          ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            )
          : const Icon(Icons.route, size: 20),
      label: Text(_loading ? 'Đang tính lộ trình...' : 'Tính lộ trình tối ưu'),
    );
  }
}

class _MissingKeyBanner extends StatelessWidget {
  const _MissingKeyBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.danger.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppTheme.radius),
      ),
      child: Row(
        children: [
          const Icon(Icons.key_off_outlined, color: AppColors.danger),
          const Gap(12),
          Expanded(
            child: Text(
              'Chưa có Google API key. Chạy app với '
              '--dart-define-from-file=env.json.',
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: AppColors.danger),
            ),
          ),
        ],
      ),
    );
  }
}
