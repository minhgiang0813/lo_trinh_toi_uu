import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Ký hiệu điểm xuất phát: vòng tròn rỗng.
class StartBadge extends StatelessWidget {
  const StartBadge({super.key, this.size = 28});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: Center(
        child: Container(
          width: size * 0.5,
          height: size * 0.5,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.start, width: 3),
          ),
        ),
      ),
    );
  }
}

/// Ký hiệu điểm kết thúc: ghim màu nhấn.
class EndBadge extends StatelessWidget {
  const EndBadge({super.key, this.size = 28});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: Icon(Icons.location_on, color: AppColors.end, size: size * 0.85),
    );
  }
}

/// Ký hiệu điểm dừng: vòng tròn có số thứ tự.
class NumberBadge extends StatelessWidget {
  const NumberBadge(this.number, {super.key, this.size = 28});

  final int number;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: AppColors.primarySoft,
        shape: BoxShape.circle,
      ),
      child: Text(
        '$number',
        style: TextStyle(
          color: AppColors.stop,
          fontWeight: FontWeight.w700,
          fontSize: size * 0.44,
        ),
      ),
    );
  }
}

/// Đường chấm dọc nối các điểm.
class DottedLine extends StatelessWidget {
  const DottedLine({super.key, this.color = AppColors.faint});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _DotsPainter(color),
      child: const SizedBox(width: 2, height: double.infinity),
    );
  }
}

class _DotsPainter extends CustomPainter {
  _DotsPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    const gap = 5.0;
    for (var y = gap / 2; y < size.height; y += gap) {
      canvas.drawCircle(Offset(size.width / 2, y), 1, paint);
    }
  }

  @override
  bool shouldRepaint(_DotsPainter old) => old.color != color;
}
