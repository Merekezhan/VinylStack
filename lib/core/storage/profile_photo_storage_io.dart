import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';

class ProfilePhotoStorage {
  static Future<String> save(Uint8List bytes) async {
    final directory = await getApplicationDocumentsDirectory();

    final path =
        '${directory.path}/profile_${DateTime.now().microsecondsSinceEpoch}.jpg';

    final file = File(path);

    await file.writeAsBytes(bytes);

    return file.path;
  }

  static Future<Uint8List> read(String path) {
    return File(path).readAsBytes();
  }

  static Future<void> delete(String path) async {
    final file = File(path);

    if (await file.exists()) {
      await file.delete();
    }
  }
}
