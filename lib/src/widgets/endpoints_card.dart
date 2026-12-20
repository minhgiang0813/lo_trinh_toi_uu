import 'package:material_ui/material_ui.dart';

import '../models/route_point.dart';
import '../theme/app_theme.dart';
import 'route_badges.dart';

/// Thẻ gộp điểm xuất phát và điểm kết thúc, có nút đổi chỗ ở bên phải.
class EndpointsCard extends StatelessWidget {
  const EndpointsCard({
    super.key,
    required this.start,
    required this.end,
    required this.onPickStart,
    required this.onPickEnd,
    required this.onClearStart,
    required this.onClearEnd,
    required this.onSwap,
  });

  final RoutePoint? start;
  final RoutePoint? end;
  final VoidCallback onPickStart;
  final VoidCallback onPickEnd;
  final VoidCallback onClearStart;
  final VoidCallback onClearEnd;
  final VoidCallback? onSwap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Row(
        children: [
          Expanded(
            child: Column(
              children: [
                _EndpointRow(
                  badge: const StartBadge(),
                  label: 'Xuất phát',
                  placeholder: 'Chọn điểm xuất phát',
                  point: start,
                  onTap: onPickStart,
                  onClear: onClearStart,
                  lineBelow: true,
                ),
                const Padding(
                  padding: EdgeInsets.only(left: 56),
                  child: Divider(),
                ),
                _EndpointRow(
                  badge: const EndBadge(),
                  label: 'Kết thúc',
                  placeholder: 'Chọn điểm kết thúc',
                  point: end,
                  onTap: onPickEnd,
                  onClear: onClearEnd,
                  lineAbove: true,
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: IconButton(
              tooltip: 'Đổi điểm đầu và điểm cuối',
              onPressed: onSwap,
              style: IconButton.styleFrom(
                side: const BorderSide(color: AppColors.border),
              ),
              icon: const Icon(Icons.swap_vert, size: 20),
            ),
          ),
        ],
      ),
    );
  }
}

class _EndpointRow extends StatelessWidget {
  const _EndpointRow({
    required this.badge,
    required this.label,
    required this.placeholder,
    required this.point,
    required this.onTap,
    required this.onClear,
    this.lineAbove = false,
    this.lineBelow = false,
  });

  final Widget badge;
  final String label;
  final String placeholder;
  final RoutePoint? point;
  final VoidCallback onTap;
  final VoidCallback onClear;
  final bool lineAbove;
  final bool lineBelow;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = point;
    final title = p == null ? null : (p.name.isEmpty ? p.address : p.name);
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        height: 68,
        child: Row(
          children: [
            SizedBox(
              width: 56,
              child: Column(
                children: [
                  Expanded(
                    child: lineAbove ? const DottedLine() : const SizedBox(),
                  ),
                  badge,
                  Expanded(
                    child: lineBelow ? const DottedLine() : const SizedBox(),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label.toUpperCase(), style: theme.textTheme.labelSmall),
                  const SizedBox(height: 2),
                  Text(
                    title ?? placeholder,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: title == null ? AppColors.faint : AppColors.ink,
                      fontWeight: title == null ? null : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            if (p != null)
              IconButton(
                tooltip: 'Xóa',
                onPressed: onClear,
                icon: const Icon(Icons.close, size: 18, color: AppColors.faint),
              ),
          ],
        ),
      ),
    );
  }
}
