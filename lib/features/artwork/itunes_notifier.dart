import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'itunes_album.dart';
import 'itunes_repository.dart';

class ItunesNotifier extends ChangeNotifier {
  ItunesNotifier(this._repository);

  final ItunesRepository _repository;

  List<ItunesAlbum> _items = [];
  ApiException? _error;

  bool _isLoading = false;
  bool _disposed = false;

  int _requestId = 0;

  List<ItunesAlbum> get items => List.unmodifiable(_items);
  ApiException? get error => _error;
  bool get isLoading => _isLoading;

  Future<void> search({required String title, required String artist}) async {
    if (_disposed) return;

    final requestId = ++_requestId;

    _isLoading = true;
    _error = null;
    _items = [];

    notifyListeners();

    try {
      final result = await _repository.search(title: title, artist: artist);

      if (_disposed || requestId != _requestId) return;

      _items = result;
    } on ApiException catch (error) {
      if (_disposed || requestId != _requestId) return;

      _error = error;
    } finally {
      if (!_disposed && requestId == _requestId) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
