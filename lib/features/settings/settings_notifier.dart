import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'app_settings.dart';
import 'settings_repository.dart';

class SettingsNotifier extends ChangeNotifier {
  SettingsNotifier(
    this._repository, {
    AppSettings initialSettings = const AppSettings(),
  }) : _settings = initialSettings;

  final SettingsRepository _repository;

  AppSettings _settings;

  ApiException? _error;

  bool _isLoading = false;
  bool _isSaving = false;
  bool _disposed = false;

  String get displayName => _settings.displayName;

  bool get isDarkMode => _settings.isDarkMode;

  String? get photoPath => _settings.photoPath;

  ApiException? get error => _error;

  bool get isLoading => _isLoading;

  bool get isSaving => _isSaving;

  Future<void> load() async {
    if (_disposed || _isLoading || _isSaving) {
      return;
    }

    _isLoading = true;
    _error = null;
    _notify();

    try {
      final result = await _repository.load();

      if (!_disposed) {
        _settings = result;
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

  Future<bool> setDarkMode(bool value) {
    return _save(_settings.copyWith(isDarkMode: value));
  }

  Future<bool> setDisplayName(String value) async {
    final name = value.trim();

    if (name.isEmpty || name.length > 40) {
      return false;
    }

    return _save(_settings.copyWith(displayName: name));
  }

  Future<bool> setPhotoPath(String path) {
    return _save(_settings.copyWith(photoPath: path));
  }

  Future<bool> removePhoto() {
    return _save(_settings.copyWith(clearPhoto: true));
  }

  Future<bool> _save(AppSettings settings) async {
    if (_disposed || _isSaving || _isLoading) {
      return false;
    }

    _isSaving = true;
    _error = null;
    _notify();

    try {
      await _repository.save(settings);

      if (_disposed) return false;

      _settings = settings;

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
