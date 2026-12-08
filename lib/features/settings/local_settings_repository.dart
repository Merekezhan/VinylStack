import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../core/api/api_exception.dart';
import 'app_settings.dart';
import 'settings_repository.dart';

class LocalSettingsRepository implements SettingsRepository {
  LocalSettingsRepository(this._preferences);

  final SharedPreferences _preferences;

  static const _key = 'vinylstack_settings';

  @override
  Future<AppSettings> load() async {
    final raw = _preferences.getString(_key);

    if (raw == null) {
      return const AppSettings();
    }

    try {
      return AppSettings.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } on FormatException {
      throw const BadResponseException('Could not read settings.');
    } on TypeError {
      throw const BadResponseException('Invalid settings data.');
    }
  }

  @override
  Future<void> save(AppSettings settings) async {
    final saved = await _preferences.setString(
      _key,
      jsonEncode(settings.toJson()),
    );

    if (!saved) {
      throw const BadResponseException('Could not save settings.');
    }
  }
}
