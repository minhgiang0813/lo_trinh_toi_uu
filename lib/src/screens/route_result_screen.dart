import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:gap/gap.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/optimized_route.dart';
import '../models/route_point.dart';
import '../services/analytics_service.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../utils/google_maps_link.dart';
import '../widgets/route_badges.dart';
import '../widgets/route_map.dart';

/// Hiển thị lộ trình tối ưu: bản đồ, thứ tự mới, thời gian và quãng đường
/// từng chặng.
///
/// Trả về `true` khi người dùng bấm nút dưới cùng: mở Google Maps theo thứ tự
/// mới và áp dụng thứ tự đó vào danh sách.
class RouteResultScreen extends StatelessWidget {
  const RouteResultScreen({super.key, required this.route});

  final OptimizedRoute route;

  static Future<bool?> open(BuildContext context, OptimizedRoute route) =>
      Navigator.of(context).push<bool>(
        MaterialPageRoute(builder: (_) => RouteResultScreen(route: route)),
      );

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final wide = box.maxWidth >= 900;
        final action = _ActionButton(
          route: route,
          onPressed: () => _applyAndOpenMaps(context),
        );
        final appBar = AppBar(
          titleSpacing: 0,
          title: const Text('Lộ trình tối ưu'),
        );

        if (wide) {
          return Scaffold(
            appBar: appBar,
            body: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  width: 420,
                  decoration: const BoxDecoration(
                    color: AppColors.surface,
                    border: Border(
                      top: BorderSide(color: AppColors.border),
                      right: BorderSide(color: AppColors.border),
                    ),
                  ),
                  child: Column(
                    children: [
                      Expanded(child: _RouteDetails(route: route)),
                      const Divider(),
                      Padding(padding: const EdgeInsets.all(16), child: action),
                    ],
                  ),
                ),
                Expanded(child: RouteMap(route: route)),
              ],
            ),
          );
        }

        // Màn hình hẹp: bản đồ ở trên, bảng chi tiết bo góc phủ lên mép dưới.
        return Scaffold(
          appBar: appBar,
          body: LayoutBuilder(
            builder: (context, body) {
              final mapHeight = math.min(body.maxHeight * 0.45, 420.0);
              return Stack(
                children: [
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    height: mapHeight + 24,
                    child: RouteMap(route: route),
                  ),
                  Positioned(
                    top: mapHeight,
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: Container(
                      clipBehavior: Clip.antiAlias,
                      decoration: const BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(24),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Color(0x14000000),
                            blurRadius: 16,
                            offset: Offset(0, -4),
                          ),
                        ],
                      ),
                      child: _RouteDetails(route: route),
                    ),
                  ),
                ],
              );
            },
          ),
          bottomNavigationBar: Container(
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: action,
              ),
            ),
          ),
        );
      },
    );
  }

  /// Mở Google Maps theo đúng thứ tự mới, rồi quay về màn hình chính và
  /// áp dụng thứ tự đó vào danh sách.
  Future<void> _applyAndOpenMaps(BuildContext context) async {
    AnalyticsService.instance.googleMapsOpened(
      stopCount: route.orderedStops.length,
    );
    final nav = Navigator.of(context);
    final parts = googleMapsLinks(route.points);
    if (parts.length == 1) {
      await _launchMaps(context, parts.first.uri);
    } else if (parts.length > 1) {
      await showModalBottomSheet<void>(
        context: context,
        builder: (_) => _MapsPartsSheet(route: route, parts: parts),
      );
    }
    if (nav.mounted) nav.pop(true);
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({required this.route, required this.onPressed});

  final OptimizedRoute route;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.navigation_outlined, size: 20),
      label: Text(
        route.orderedStops.length < 2
            ? 'Mở trong Google Maps'
            : 'Áp dụng thứ tự và mở Google Maps',
      ),
    );
  }
}

Future<void> _launchMaps(BuildContext context, Uri uri) async {
  final messenger = ScaffoldMessenger.of(context);
  var ok = false;
  try {
    ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    ok = false;
  }
  if (!ok) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Không mở được Google Maps.')),
      );
  }
}

/// Tổng thời gian, quãng đường và dòng thời gian các điểm theo thứ tự mới.
class _RouteDetails extends StatelessWidget {
  const _RouteDetails({required this.route});

  final OptimizedRoute route;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final points = route.points;
    final last = points.length - 1;
    final stopCount = route.orderedStops.length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      children: [
        IntrinsicHeight(
          child: Row(
            children: [
              Expanded(
                child: _Stat(
                  label: 'Tổng thời gian',
                  value: formatDuration(route.duration),
                ),
              ),
              const VerticalDivider(width: 32),
              Expanded(
                child: _Stat(
                  label: 'Quãng đường',
                  value: formatDistance(route.distanceMeters),
                ),
              ),
            ],
          ),
        ),
        const Gap(12),
        Row(
          children: [
            const Icon(
              Icons.directions_car_outlined,
              size: 16,
              color: AppColors.muted,
            ),
            const Gap(6),
            Expanded(
              child: Text(
                'Ô tô · theo giao thông hiện tại · $stopCount điểm dừng',
                style: theme.textTheme.bodySmall,
              ),
            ),
          ],
        ),
        const Gap(20),
        const Divider(),
        const Gap(20),
        Text('Thứ tự đi', style: theme.textTheme.titleSmall),
        const Gap(12),
        for (var i = 0; i < points.length; i++) ...[
          _TimelinePoint(
            point: points[i],
            badge: i == 0
                ? const StartBadge()
                : i == last
                ? const EndBadge()
                : NumberBadge(i),
            caption: i == 0
                ? 'Xuất phát'
                : i == last
                ? 'Kết thúc'
                : null,
            lineAbove: i > 0,
            lineBelow: i < last,
          ),
          if (i < route.legs.length) _TimelineLeg(leg: route.legs[i]),
        ],
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label.toUpperCase(), style: theme.textTheme.labelSmall),
        const Gap(4),
        Text(value, style: theme.textTheme.headlineSmall),
      ],
    );
  }
}

const double _gutter = 40;

class _TimelinePoint extends StatelessWidget {
  const _TimelinePoint({
    required this.point,
    required this.badge,
    required this.lineAbove,
    required this.lineBelow,
    this.caption,
  });

  final RoutePoint point;
  final Widget badge;
  final bool lineAbove;
  final bool lineBelow;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasName = point.name.isNotEmpty;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: _gutter,
            child: Column(
              children: [
                SizedBox(
                  height: 8,
                  child: lineAbove ? const DottedLine() : null,
                ),
                badge,
                Expanded(
                  child: lineBelow ? const DottedLine() : const SizedBox(),
                ),
              ],
            ),
          ),
          const Gap(8),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (caption != null)
                    Text(
                      caption!.toUpperCase(),
                      style: theme.textTheme.labelSmall,
                    ),
                  Text(
                    hasName ? point.name : point.address,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (hasName)
                    Text(
                      point.address,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall,
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TimelineLeg extends StatelessWidget {
  const _TimelineLeg({required this.leg});

  final RouteLeg leg;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 36,
      child: Row(
        children: [
          const SizedBox(width: _gutter, child: DottedLine()),
          const Gap(8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(99),
            ),
            child: Text(
              '${formatDuration(leg.duration)} · '
              '${formatDistance(leg.distanceMeters)}',
              style: Theme.of(
                context,
              ).textTheme.labelMedium?.copyWith(color: AppColors.muted),
            ),
          ),
        ],
      ),
    );
  }
}

/// Lộ trình quá dài cho một liên kết: chia thành nhiều phần, mở lần lượt.
class _MapsPartsSheet extends StatefulWidget {
  const _MapsPartsSheet({required this.route, required this.parts});

  final OptimizedRoute route;
  final List<MapsLinkPart> parts;

  @override
  State<_MapsPartsSheet> createState() => _MapsPartsSheetState();
}

class _MapsPartsSheetState extends State<_MapsPartsSheet> {
  final Set<int> _opened = {};

  String _label(int i) {
    final last = widget.route.points.length - 1;
    final p = widget.route.points[i];
    final name = p.name.isEmpty ? p.address : p.name;
    final tag = i == 0 ? 'Đ' : (i == last ? 'C' : '$i');
    return '$tag. $name';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        children: [
          Text(
            'Mở Google Maps theo từng phần',
            style: theme.textTheme.titleMedium,
          ),
          const Gap(6),
          Text(
            'Google Maps chỉ nhận tối đa $mapsUrlMaxWaypoints điểm dừng '
            'mỗi lần, nên lộ trình được chia thành '
            '${widget.parts.length} phần. Mở lần lượt từng phần.',
            style: theme.textTheme.bodySmall,
          ),
          const Gap(16),
          for (var k = 0; k < widget.parts.length; k++) ...[
            Card(
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 4,
                ),
                leading: _opened.contains(k)
                    ? const CircleAvatar(
                        radius: 14,
                        backgroundColor: AppColors.primary,
                        child: Icon(Icons.check, size: 16, color: Colors.white),
                      )
                    : NumberBadge(k + 1),
                title: Text('Phần ${k + 1}', style: theme.textTheme.titleSmall),
                subtitle: Text(
                  '${_label(widget.parts[k].fromIndex)}\n'
                  '→ ${_label(widget.parts[k].toIndex)}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall,
                ),
                isThreeLine: true,
                trailing: const Icon(Icons.open_in_new, size: 18),
                onTap: () {
                  setState(() => _opened.add(k));
                  _launchMaps(context, widget.parts[k].uri);
                },
              ),
            ),
            const Gap(8),
          ],
          const Gap(8),
          OutlinedButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Xong'),
          ),
        ],
      ),
    );
  }
}
