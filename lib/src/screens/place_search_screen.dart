import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/place_suggestion.dart';
import '../models/route_point.dart';
import '../services/places_service.dart';
import '../theme/app_theme.dart';

/// Màn hình tìm địa chỉ. Trả về [RoutePoint] khi người dùng chọn một gợi ý.
class PlaceSearchScreen extends StatefulWidget {
  const PlaceSearchScreen({super.key, required this.title, this.service});

  final String title;
  final PlacesService? service;

  static Future<RoutePoint?> open(
    BuildContext context, {
    required String title,
  }) {
    return Navigator.of(context).push<RoutePoint>(
      MaterialPageRoute(builder: (_) => PlaceSearchScreen(title: title)),
    );
  }

  @override
  State<PlaceSearchScreen> createState() => _PlaceSearchScreenState();
}

class _PlaceSearchScreenState extends State<PlaceSearchScreen> {
  late final PlacesService _service = widget.service ?? PlacesService();
  final _controller = TextEditingController();
  final String _sessionToken = PlacesService.newSessionToken();

  Timer? _debounce;
  int _requestId = 0;
  bool _loading = false;
  bool _resolving = false;
  String? _error;
  List<PlaceSuggestion> _suggestions = const [];

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    if (widget.service == null) _service.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () => _search(value));
  }

  Future<void> _search(String value) async {
    final id = ++_requestId;
    if (value.trim().length < 2) {
      setState(() {
        _suggestions = const [];
        _loading = false;
        _error = null;
      });
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final result = await _service.autocomplete(
        value,
        sessionToken: _sessionToken,
      );
      if (!mounted || id != _requestId) return;
      setState(() => _suggestions = result);
    } catch (e) {
      if (!mounted || id != _requestId) return;
      setState(() => _error = e.toString());
    } finally {
      if (mounted && id == _requestId) setState(() => _loading = false);
    }
  }

  Future<void> _select(PlaceSuggestion s) async {
    setState(() {
      _resolving = true;
      _error = null;
    });
    try {
      final point = await _service.placeDetails(
        s.placeId,
        sessionToken: _sessionToken,
      );
      if (!mounted) return;
      Navigator.of(context).pop(point);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _resolving = false;
        _error = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final busy = _loading || _resolving;
    final typed = _controller.text.trim().length >= 2;
    return Scaffold(
      appBar: AppBar(titleSpacing: 0, title: Text(widget.title)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                child: TextField(
                  controller: _controller,
                  autofocus: true,
                  enabled: !_resolving,
                  textInputAction: TextInputAction.search,
                  onChanged: (v) {
                    setState(() {}); // cập nhật nút xóa
                    _onChanged(v);
                  },
                  onSubmitted: _search,
                  decoration: InputDecoration(
                    hintText: 'Tìm địa điểm hoặc địa chỉ',
                    prefixIcon: const Icon(
                      Icons.search,
                      color: AppColors.muted,
                    ),
                    suffixIcon: _controller.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Xóa',
                            icon: const Icon(Icons.close, size: 18),
                            onPressed: () {
                              _controller.clear();
                              _search('');
                            },
                          ),
                  ),
                ),
              ),
              SizedBox(
                height: 2,
                child: busy
                    ? const LinearProgressIndicator(minHeight: 2)
                    : null,
              ),
              if (_error != null)
                Container(
                  margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.danger.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.error_outline,
                        color: AppColors.danger,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _error!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppColors.danger,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              Expanded(
                child: _suggestions.isEmpty
                    ? _SearchHint(
                        text: typed && !busy && _error == null
                            ? 'Không tìm thấy địa điểm phù hợp.'
                            : 'Gõ ít nhất 2 ký tự để xem gợi ý.',
                      )
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                        children: [
                          Card(
                            clipBehavior: Clip.antiAlias,
                            child: Column(
                              children: [
                                for (
                                  var i = 0;
                                  i < _suggestions.length;
                                  i++
                                ) ...[
                                  if (i > 0)
                                    const Padding(
                                      padding: EdgeInsets.only(left: 64),
                                      child: Divider(),
                                    ),
                                  _SuggestionTile(
                                    suggestion: _suggestions[i],
                                    enabled: !_resolving,
                                    onTap: () => _select(_suggestions[i]),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SuggestionTile extends StatelessWidget {
  const _SuggestionTile({
    required this.suggestion,
    required this.enabled,
    required this.onTap,
  });

  final PlaceSuggestion suggestion;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = suggestion;
    return InkWell(
      onTap: enabled ? onTap : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: const BoxDecoration(
                color: AppColors.background,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.place_outlined,
                size: 18,
                color: AppColors.muted,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.mainText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (s.secondaryText.isNotEmpty)
                    Text(
                      s.secondaryText,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchHint extends StatelessWidget {
  const _SearchHint({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 48),
      child: Column(
        children: [
          const Icon(Icons.travel_explore, size: 36, color: AppColors.faint),
          const SizedBox(height: 12),
          Text(text, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}
