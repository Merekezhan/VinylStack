import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'album.dart';
import 'album_repository.dart';

class CatalogueNotifier extends ChangeNotifier {
  CatalogueNotifier(this._repository);

  final AlbumRepository _repository;

  static const _pageSize = 6;

  List<Album> _items = [];
  ApiException? _error;

  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _isStale = false;
  bool _hasMore = false;
  bool _disposed = false;

  String _query = '';
  int _nextOffset = 0;
  int _requestId = 0;

  Timer? _debounce;

  List<Album> get items => List.unmodifiable(_items);
  ApiException? get error => _error;

  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get isStale => _isStale;
  bool get hasMore => _hasMore;

  String get query => _query;
  int get count => _items.length;

  bool get isEmpty => !_isLoading && _error == null && _items.isEmpty;

  Future<void> load() async {
    _debounce?.cancel();

    final requestId = ++_requestId;

    _isLoading = true;
    _isLoadingMore = false;
    _error = null;
    _isStale = false;
    _hasMore = false;
    _nextOffset = 0;
    _items = [];

    _notify();

    try {
      final result = await _repository.search(
        query: _query,
        limit: _pageSize,
        offset: 0,
      );

      if (_disposed || requestId != _requestId) {
        return;
      }

      _items = result.items;
      _isStale = result.isStale;
      _hasMore = result.hasMore && !result.isStale;
      _nextOffset = result.offset + result.items.length;
    } on ApiException catch (error) {
      if (!_disposed && requestId == _requestId) {
        _error = error;
      }
    } finally {
      if (!_disposed && requestId == _requestId) {
        _isLoading = false;
        _notify();
      }
    }
  }

  void setQuery(String value) {
    _query = value.trim();

    _debounce?.cancel();

    _requestId++;
    _isLoading = true;
    _isLoadingMore = false;
    _hasMore = false;
    _error = null;

    _notify();

    _debounce = Timer(
      const Duration(milliseconds: 500),
      () => unawaited(load()),
    );
  }

  Future<void> refresh() => load();

  Future<void> retry() => load();

  Future<void> loadMore() async {
    if (_isLoading || _isLoadingMore || !_hasMore || _disposed) {
      return;
    }

    final requestId = _requestId;

    _isLoadingMore = true;
    _error = null;

    _notify();

    try {
      final result = await _repository.search(
        query: _query,
        limit: _pageSize,
        offset: _nextOffset,
      );

      if (_disposed || requestId != _requestId) {
        return;
      }

      if (result.isStale) {
        _isStale = true;
        _hasMore = false;
        return;
      }

      _items = [..._items, ...result.items];
      _nextOffset = result.offset + result.items.length;
      _hasMore = result.hasMore;
    } on ApiException catch (error) {
      if (!_disposed && requestId == _requestId) {
        _error = error;
      }
    } finally {
      if (!_disposed && requestId == _requestId) {
        _isLoadingMore = false;
        _notify();
      }
    }
  }

  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _requestId++;
    _debounce?.cancel();
    super.dispose();
  }
}
