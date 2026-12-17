import 'dart:async';

import 'package:flutter/material.dart';

import '../models/place_suggestion.dart';
import '../models/route_point.dart';
import '../services/places_service.dart';

/// Màn hình tìm địa chỉ. Trả về [RoutePoint] khi người dùng chọn một gợi ý.
class PlaceSearchScreen extends StatefulWidget {
  const PlaceSearchScreen({super.key, required this.title, this.service});

  final String title;
  final PlacesService? service;

  static Future<RoutePoint?> open(BuildContext context, {required String title}) {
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
      final result =
          await _service.autocomplete(value, sessionToken: _sessionToken);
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
      final point =
          await _service.placeDetails(s.placeId, sessionToken: _sessionToken);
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
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              controller: _controller,
              autofocus: true,
              enabled: !_resolving,
              textInputAction: TextInputAction.search,
              onChanged: _onChanged,
              onSubmitted: _search,
              decoration: InputDecoration(
                hintText: 'Nhập tên địa điểm hoặc địa chỉ',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _controller.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _controller.clear();
                          _search('');
                        },
                      ),
                border: const OutlineInputBorder(),
              ),
            ),
          ),
          if (_loading || _resolving) const LinearProgressIndicator(),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          Expanded(
            child: ListView.separated(
              itemCount: _suggestions.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, i) {
                final s = _suggestions[i];
                return ListTile(
                  leading: const Icon(Icons.place_outlined),
                  title: Text(s.mainText),
                  subtitle: s.secondaryText.isEmpty ? null : Text(s.secondaryText),
                  enabled: !_resolving,
                  onTap: () => _select(s),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
