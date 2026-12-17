import 'package:flutter/material.dart';

import '../models/route_point.dart';

/// Ô hiển thị một điểm (điểm đầu/cuối hoặc điểm dừng).
class PointTile extends StatelessWidget {
  const PointTile({
    super.key,
    required this.leading,
    required this.placeholder,
    required this.point,
    required this.onTap,
    this.onClear,
    this.trailing,
  });

  final Widget leading;
  final String placeholder;
  final RoutePoint? point;
  final VoidCallback onTap;
  final VoidCallback? onClear;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final p = point;
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        leading: leading,
        title: Text(
          p == null ? placeholder : (p.name.isEmpty ? p.address : p.name),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: p == null
              ? TextStyle(color: theme.colorScheme.onSurfaceVariant)
              : null,
        ),
        subtitle: p == null || p.name.isEmpty
            ? null
            : Text(p.address, maxLines: 1, overflow: TextOverflow.ellipsis),
        onTap: onTap,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (p != null && onClear != null)
              IconButton(
                tooltip: 'Xóa',
                icon: const Icon(Icons.close),
                onPressed: onClear,
              ),
            ?trailing,
          ],
        ),
      ),
    );
  }
}
