import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class CatalogueCache {
  static const _prefix = 'catalogue_cache_';

  Future<void> save(String key, Map<String, dynamic> data) async {
    final preferences = await SharedPreferences.getInstance();

    await preferences.setString('$_prefix$key', jsonEncode(data));
  }

  Future<Map<String, dynamic>?> read(String key) async {
    final preferences = await SharedPreferences.getInstance();

    final raw = preferences.getString('$_prefix$key');

    if (raw == null) {
      return null;
    }

    return jsonDecode(raw) as Map<String, dynamic>;
  }

  Future<void> clear() async {
    final preferences = await SharedPreferences.getInstance();

    final keys = preferences
        .getKeys()
        .where((key) => key.startsWith(_prefix))
        .toList();

    for (final key in keys) {
      await preferences.remove(key);
    }
  }
}
