import 'dart:convert';
import 'dart:typed_data';

class ProfilePhotoStorage {
  static Future<String> save(Uint8List bytes) async {
    return base64Encode(bytes);
  }

  static Future<Uint8List> read(String path) async {
    return base64Decode(path);
  }

  static Future<void> delete(String path) async {}
}
