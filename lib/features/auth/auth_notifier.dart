import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'auth_repository.dart';

class AuthNotifier extends ChangeNotifier {
  AuthNotifier(this._repository);

  final AuthRepository _repository;

  bool _signedIn = false;
  bool _isInitializing = true;
  bool _isBusy = false;
  bool _disposed = false;

  ApiException? _error;

  bool get signedIn => _signedIn;

  bool get isInitializing => _isInitializing;

  bool get isBusy => _isBusy;

  ApiException? get error => _error;

  Future<void> initialize() async {
    try {
      final signedIn = await _repository.hasSession();

      if (!_disposed) {
        _signedIn = signedIn;
      }
    } on Exception {
      _signedIn = false;

      _error = const BadResponseException('Could not restore your session.');
    } finally {
      _isInitializing = false;
      _notify();
    }
  }

  Future<bool> signIn(String email, String password) async {
    if (_isBusy || _disposed) return false;

    _isBusy = true;
    _error = null;
    _notify();

    try {
      await _repository.signIn(email, password);

      if (_disposed) return false;

      _signedIn = true;

      return true;
    } on ApiException catch (error) {
      _error = error;

      return false;
    } on Exception {
      _error = const BadResponseException('Could not save your session.');

      return false;
    } finally {
      _isBusy = false;
      _notify();
    }
  }

  Future<void> signOut() async {
    if (_isBusy || _disposed) return;

    _isBusy = true;
    _error = null;
    _notify();

    try {
      await _repository.signOut();

      _signedIn = false;
    } on Exception {
      _error = const BadResponseException(
        'Could not sign out. Please try again.',
      );
    } finally {
      _isBusy = false;
      _notify();
    }
  }

  Future<void> handleUnauthorized() async {
    if (_disposed) return;

    try {
      await _repository.signOut();
    } on Exception {
      // The current session is no longer valid.
    } finally {
      if (!_disposed) {
        _signedIn = false;
        _error = const UnauthorizedException(
          'Your session expired. Please sign in again.',
        );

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
    super.dispose();
  }
}
