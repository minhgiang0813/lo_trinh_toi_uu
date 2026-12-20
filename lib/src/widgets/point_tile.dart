import 'package:material_ui/material_ui.dart';

import '../models/route_point.dart';
import '../theme/app_theme.dart';

/// Một hàng điểm dừng: ký hiệu, tên, địa chỉ, nút xóa và tay kéo.
class PointTile extends StatelessWidget {
  const PointTile({
    super.key,
    required this.leading,
    required this.point,
    required this.onTap,
    this.onClear,
    this.trailing,
  });

  final Widget leading;
  final RoutePoint point;
  final VoidCallback onTap;
  final VoidCallback? onClear;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = point;
    final hasName = p.name.isNotEmpty;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 4, 10),
          child: Row(
            children: [
              leading,
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hasName ? p.name : p.address,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (hasName)
                      Text(
                        p.address,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall,
                      ),
                  ],
                ),
              ),
              if (onClear != null)
                IconButton(
                  tooltip: 'Xóa',
                  onPressed: onClear,
                  icon: const Icon(
                    Icons.close,
                    size: 18,
                    color: AppColors.faint,
                  ),
                ),
              ?trailing,
            ],
          ),
        ),
      ),
    );
  }
}
