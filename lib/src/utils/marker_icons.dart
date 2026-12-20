import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

/// Vẽ biểu tượng tròn có chữ/số ở giữa để làm marker trên bản đồ.
Future<BitmapDescriptor> circleMarker(
  String label,
  Color color, {
  double size = 30,
}) async {
  const ratio = 3.0;
  final px = size * ratio;
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  final center = Offset(px / 2, px / 2);

  canvas.drawCircle(center, px / 2, Paint()..color = Colors.white);
  canvas.drawCircle(center, px / 2 - 2 * ratio, Paint()..color = color);

  final tp = TextPainter(
    text: TextSpan(
      text: label,
      style: TextStyle(
        color: Colors.white,
        fontSize: (label.length > 2 ? 10 : 13) * ratio,
        fontWeight: FontWeight.bold,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));

  final image = await recorder.endRecording().toImage(px.round(), px.round());
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  return BitmapDescriptor.bytes(
    bytes!.buffer.asUint8List(),
    width: size,
    height: size,
  );
}
