/// Định dạng thời gian và quãng đường để hiển thị.
String formatDuration(Duration d) {
  final totalMinutes = (d.inSeconds / 60).round();
  if (totalMinutes < 1) return 'dưới 1 phút';
  final h = totalMinutes ~/ 60;
  final m = totalMinutes % 60;
  if (h == 0) return '$m phút';
  if (m == 0) return '$h giờ';
  return '$h giờ $m phút';
}

String formatDistance(int meters) {
  if (meters < 1000) return '$meters m';
  final km = meters / 1000;
  final text = km >= 100 ? km.round().toString() : km.toStringAsFixed(1);
  return '${text.replaceAll('.', ',')} km';
}
