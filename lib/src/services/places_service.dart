import 'dart:convert';
import 'dart:math';

import 'package:http/http.dart' as http;

import '../configs/app_config.dart';
import '../models/place_suggestion.dart';
import '../models/route_point.dart';

class PlacesException implements Exception {
  PlacesException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Gọi Google Places API (New) qua REST để gợi ý và tra cứu địa chỉ.
///
/// Mỗi lần người dùng mở màn hình tìm kiếm là một "phiên" (session token):
/// các lần gõ gợi ý + 1 lần lấy chi tiết được Google tính phí như 1 phiên.
class PlacesService {
  PlacesService({http.Client? client, String? apiKey})
    : _client = client ?? http.Client(),
      _apiKey = apiKey ?? AppConfig.googleApiKey;

  final http.Client _client;
  final String _apiKey;

  static const _base = 'https://places.googleapis.com/v1';

  /// Tạo session token mới (UUID v4).
  static String newSessionToken() {
    final rnd = Random.secure();
    final b = List<int>.generate(16, (_) => rnd.nextInt(256));
    b[6] = (b[6] & 0x0f) | 0x40;
    b[8] = (b[8] & 0x3f) | 0x80;
    final h = b.map((e) => e.toRadixString(16).padLeft(2, '0')).join();
    return '${h.substring(0, 8)}-${h.substring(8, 12)}-${h.substring(12, 16)}-'
        '${h.substring(16, 20)}-${h.substring(20)}';
  }

  Map<String, String> _headers({String? fieldMask}) => {
    'Content-Type': 'application/json',
    'X-Goog-Api-Key': _apiKey,
    if (fieldMask != null) 'X-Goog-FieldMask': fieldMask,
  };

  void _ensureKey() {
    if (_apiKey.isEmpty) {
      throw PlacesException(
        'Chưa có API key. Chạy app với '
        '--dart-define=GOOGLE_MAPS_API_KEY=<key của bạn>.',
      );
    }
  }

  /// Gợi ý địa chỉ theo chuỗi người dùng gõ.
  Future<List<PlaceSuggestion>> autocomplete(
    String input, {
    required String sessionToken,
  }) async {
    _ensureKey();
    final text = input.trim();
    if (text.isEmpty) return const [];

    final res = await _client.post(
      Uri.parse('$_base/places:autocomplete'),
      headers: _headers(),
      body: jsonEncode({
        'input': text,
        'sessionToken': sessionToken,
        'languageCode': AppConfig.languageCode,
        'regionCode': AppConfig.regionCode,
      }),
    );
    final data = _decode(res);

    final suggestions = (data['suggestions'] as List?) ?? const [];
    return suggestions
        .map((s) => (s as Map<String, dynamic>)['placePrediction'])
        .whereType<Map<String, dynamic>>()
        .map((p) {
          final fmt = p['structuredFormat'] as Map<String, dynamic>?;
          final main = (fmt?['mainText'] as Map?)?['text'] as String?;
          final secondary = (fmt?['secondaryText'] as Map?)?['text'] as String?;
          final full = (p['text'] as Map?)?['text'] as String? ?? '';
          return PlaceSuggestion(
            placeId: p['placeId'] as String,
            mainText: main ?? full,
            secondaryText: secondary ?? '',
          );
        })
        .toList();
  }

  /// Lấy tọa độ và địa chỉ đầy đủ của một địa điểm.
  Future<RoutePoint> placeDetails(
    String placeId, {
    required String sessionToken,
  }) async {
    _ensureKey();
    final uri = Uri.parse('$_base/places/$placeId').replace(
      queryParameters: {
        'sessionToken': sessionToken,
        'languageCode': AppConfig.languageCode,
        'regionCode': AppConfig.regionCode,
      },
    );
    final res = await _client.get(
      uri,
      headers: _headers(fieldMask: 'id,displayName,formattedAddress,location'),
    );
    final data = _decode(res);

    final location = data['location'] as Map<String, dynamic>?;
    if (location == null) {
      throw PlacesException('Không lấy được tọa độ của địa điểm này.');
    }
    return RoutePoint(
      id: newSessionToken(),
      placeId: data['id'] as String? ?? placeId,
      name: (data['displayName'] as Map?)?['text'] as String? ?? '',
      address: data['formattedAddress'] as String? ?? '',
      latitude: (location['latitude'] as num).toDouble(),
      longitude: (location['longitude'] as num).toDouble(),
    );
  }

  Map<String, dynamic> _decode(http.Response res) {
    final body = res.body.isEmpty
        ? <String, dynamic>{}
        : jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    if (res.statusCode != 200) {
      final msg = (body['error'] as Map?)?['message'] as String?;
      throw PlacesException(
        'Google Places báo lỗi (${res.statusCode})${msg != null ? ': $msg' : ''}',
      );
    }
    return body;
  }

  void dispose() => _client.close();
}
