import '../../core/api/api_exception.dart';
import 'app_settings.dart';
import 'settings_repository.dart';

class FakeSettingsRepository implements SettingsRepository {
  AppSettings _settings = const AppSettings();

  ApiException? failure;

  void _checkFailure() {
    final error = failure;

    if (error != null) {
      throw error;
    }
  }

  @override
  Future<AppSettings> load() async {
    _checkFailure();

    return _settings;
  }

  @override
  Future<void> save(AppSettings settings) async {
    _checkFailure();

    _settings = settings;
  }
}
