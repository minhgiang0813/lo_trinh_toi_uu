import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

import '../configs/app_config.dart';

Future<void>? _loading;

/// Chèn thẻ script Maps JavaScript API (một lần) với key lấy từ dart-define,
/// để không phải ghi key vào web/index.html.
Future<void> ensureGoogleMapsLoaded() => _loading ??= _load();

Future<void> _load() {
  final completer = Completer<void>();
  final query = Uri(
    queryParameters: {
      'key': AppConfig.googleApiKey,
      'language': AppConfig.languageCode,
      'region': AppConfig.regionCode.toUpperCase(),
    },
  ).query;
  final script = web.HTMLScriptElement()
    ..src = 'https://maps.googleapis.com/maps/api/js?$query'
    ..async = true;
  script.addEventListener(
    'load',
    ((web.Event _) {
      if (!completer.isCompleted) completer.complete();
    }).toJS,
  );
  script.addEventListener(
    'error',
    ((web.Event _) {
      _loading = null; // cho phép thử lại lần sau
      if (!completer.isCompleted) {
        completer.completeError(
          Exception('Không tải được Google Maps. Kiểm tra kết nối mạng.'),
        );
      }
    }).toJS,
  );
  web.document.head!.appendChild(script);
  return completer.future;
}
