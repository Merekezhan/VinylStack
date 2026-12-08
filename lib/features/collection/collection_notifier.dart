import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'collection_item.dart';
import 'collection_repository.dart';
import 'collection_status.dart';

class CollectionNotifier extends ChangeNotifier {
  CollectionNotifier(this._repository);

  final CollectionRepository _repository;

  List<CollectionItem> _items = [];
  ApiException? _error;

  bool _isLoading = false;
  bool _isSaving = false;
  bool _disposed = false;

  CollectionStatus? _filter;

  List<CollectionItem> get items => List.unmodifiable(_items);

  ApiException? get error => _error;
  bool get isOffline => _error is NoConnectionException;

  String? get lastError => _error?.message;

  bool get canModify => !_disposed && !_isLoading && !_isSaving && !isOffline;

  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;

  CollectionStatus? get filter => _filter;

  int get totalCount => _items.length;

  int get ownedCount => _items.where((item) => item.isOwned).length;

  int get wishlistCount => _items.where((item) => item.isWishlist).length;

  int get favoriteCount => _items.where((item) => item.isFavorite).length;

  double get averageRating {
    final ratings = _items
        .map((item) => item.rating)
        .whereType<double>()
        .toList();

    if (ratings.isEmpty) {
      return 0;
    }

    final sum = ratings.reduce((a, b) => a + b);

    return sum / ratings.length;
  }

  List<CollectionItem> get filteredItems {
    final result = _items.where((item) {
      return _filter == null || item.status == _filter;
    }).toList();

    result.sort(
      (a, b) =>
          a.albumTitle.toLowerCase().compareTo(b.albumTitle.toLowerCase()),
    );

    return List.unmodifiable(result);
  }

  void setFilter(CollectionStatus? value) {
    _filter = value;
    _notify();
  }

  Future<void> load() async {
    if (_isLoading || _isSaving || _disposed) {
      return;
    }

    _isLoading = true;
    _error = null;

    _notify();

    try {
      final result = await _repository.getAll();

      if (!_disposed) {
        _items = result;
      }
    } on ApiException catch (error) {
      if (!_disposed) {
        _error = error;
        _items = [];
      }
    } finally {
      _isLoading = false;
      _notify();
    }
  }

  Future<void> refresh() => load();

  Future<void> retry() => load();

  Future<CollectionItem?> create(CollectionItem item) async {
    if (!canModify) {
      return null;
    }

    _isSaving = true;
    _error = null;

    _notify();

    try {
      final saved = await _repository.create(item);

      if (!_disposed) {
        _items = [..._items, saved];
      }

      return saved;
    } on ApiException catch (error) {
      _error = error;
      return null;
    } finally {
      _isSaving = false;
      _notify();
    }
  }

  Future<CollectionItem?> update(CollectionItem item) async {
    if (_isSaving || _isLoading || _disposed) {
      return null;
    }

    _isSaving = true;
    _error = null;

    _notify();

    try {
      final saved = await _repository.update(item);

      if (!_disposed) {
        _items = _items.map((existing) {
          return existing.id == saved.id ? saved : existing;
        }).toList();
      }

      return saved;
    } on ApiException catch (error) {
      _error = error;
      return null;
    } finally {
      _isSaving = false;
      _notify();
    }
  }

  Future<bool> delete(String id) async {
    if (!canModify) {
      return false;
    }

    _isSaving = true;
    _error = null;

    _notify();

    try {
      await _repository.delete(id);

      if (!_disposed) {
        _items = _items.where((item) => item.id != id).toList();
      }

      return true;
    } on ApiException catch (error) {
      if (!_disposed) {
        _error = error;
      }

      return false;
    } finally {
      _isSaving = false;
      _notify();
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
    super.dispose();
  }
}
