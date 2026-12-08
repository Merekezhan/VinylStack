import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../core/api/api_exception.dart';
import 'diary_entry.dart';
import 'diary_repository.dart';

class LocalDiaryRepository implements DiaryRepository {
  LocalDiaryRepository(this._preferences);

  final SharedPreferences _preferences;

  static const _key = 'vinylstack_diary';

  @override
  Future<List<DiaryEntry>> getAll() async {
    final raw = _preferences.getString(_key);

    if (raw == null) {
      return [];
    }

    try {
      final json = jsonDecode(raw) as List<dynamic>;

      return List.unmodifiable(
        json.map((item) => DiaryEntry.fromJson(item as Map<String, dynamic>)),
      );
    } on FormatException {
      throw const BadResponseException('Could not read saved diary entries.');
    } on TypeError {
      throw const BadResponseException('Invalid diary data.');
    }
  }

  @override
  Future<void> saveAll(List<DiaryEntry> entries) async {
    final json = jsonEncode(entries.map((entry) => entry.toJson()).toList());

    final saved = await _preferences.setString(_key, json);

    if (!saved) {
      throw const BadResponseException('Could not save diary entries.');
    }
  }
}
