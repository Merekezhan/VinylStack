import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'diary_entry.dart';
import 'diary_repository.dart';

class DiaryNotifier extends ChangeNotifier {
  DiaryNotifier(this._repository);

  final DiaryRepository _repository;

  List<DiaryEntry> _entries = [];
  ApiException? _error;

  bool _isLoading = false;
  bool _isSaving = false;
  bool _disposed = false;

  List<DiaryEntry> get entries => List.unmodifiable(_entries);

  ApiException? get error => _error;

  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;

  int get totalSessions => _entries.length;

  int get uniqueRecords =>
      _entries.map((entry) => entry.collectionItemId).toSet().length;

  Future<void> load() async {
    if (_disposed || _isLoading || _isSaving) {
      return;
    }

    _isLoading = true;
    _error = null;
    _notify();

    try {
      final entries = await _repository.getAll();

      if (!_disposed) {
        _entries = _sorted(entries);
      }
    } on ApiException catch (error) {
      if (!_disposed) {
        _error = error;
      }
    } finally {
      _isLoading = false;
      _notify();
    }
  }

  Future<void> retry() => load();

  Future<bool> add(DiaryEntry entry) async {
    final updated = entry.copyWith(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
    );

    return _save([..._entries, updated]);
  }

  Future<bool> update(DiaryEntry entry) async {
    return _save(
      _entries.map((existing) {
        return existing.id == entry.id ? entry : existing;
      }).toList(),
    );
  }

  Future<bool> delete(String id) async {
    return _save(_entries.where((entry) => entry.id != id).toList());
  }

  Future<bool> _save(List<DiaryEntry> entries) async {
    if (_disposed || _isSaving || _isLoading) {
      return false;
    }

    _isSaving = true;
    _error = null;
    _notify();

    try {
      await _repository.saveAll(entries);

      if (_disposed) return false;

      _entries = _sorted(entries);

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

  List<DiaryEntry> _sorted(List<DiaryEntry> entries) {
    return List.of(entries)
      ..sort((a, b) => b.listenedAt.compareTo(a.listenedAt));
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
