import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

class CatalogueCache {
  Future<File> _file(String key) async {
    final directory = await getApplicationDocumentsDirectory();

    final cacheDirectory = Directory('${directory.path}/catalogue_cache');

    await cacheDirectory.create(recursive: true);

    final fileName = base64Url.encode(utf8.encode(key));

    return File('${cacheDirectory.path}/$fileName.json');
  }

  Future<void> save(String key, Map<String, dynamic> data) async {
    final file = await _file(key);

    await file.writeAsString(jsonEncode(data), flush: true);
  }

  Future<Map<String, dynamic>?> read(String key) async {
    final file = await _file(key);

    if (!await file.exists()) {
      return null;
    }

    final raw = await file.readAsString();

    return jsonDecode(raw) as Map<String, dynamic>;
  }

  Future<void> clear() async {
    final directory = await getApplicationDocumentsDirectory();

    final cacheDirectory = Directory('${directory.path}/catalogue_cache');

    if (await cacheDirectory.exists()) {
      await cacheDirectory.delete(recursive: true);
    }
  }
}
