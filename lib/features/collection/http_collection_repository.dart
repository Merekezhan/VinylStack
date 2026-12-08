import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import '../../core/env.dart';

import 'collection_item.dart';
import 'collection_repository.dart';

class HttpCollectionRepository implements CollectionRepository {
  HttpCollectionRepository(this._api);

  final ApiClient _api;

  String get _path => Env.collectionPath;

  @override
  Future<List<CollectionItem>> getAll() async {
    final response = await _api.get(_path);

    try {
      final json = response as List<dynamic>;

      final items = json.map(_parseItem).toList();

      return List.unmodifiable(items);
    } on TypeError {
      throw const BadResponseException(
        'Collection: expected a list of records.',
      );
    }
  }

  @override
  Future<CollectionItem> getById(String id) async {
    final response = await _api.get('$_path/$id');

    return _parseItem(response);
  }

  @override
  Future<CollectionItem> create(CollectionItem item) async {
    final body = item.toJson()
      ..remove('id')
      ..remove('createdAt');

    final response = await _api.post(_path, body);

    return _parseItem(response);
  }

  @override
  Future<CollectionItem> update(CollectionItem item) async {
    final body = item.toJson()
      ..remove('id')
      ..remove('createdAt');

    final response = await _api.put('$_path/${item.id}', body);

    return _parseItem(response);
  }

  @override
  Future<void> delete(String id) async {
    await _api.delete('$_path/$id');
  }

  CollectionItem _parseItem(dynamic response) {
    try {
      return CollectionItem.fromJson(response as Map<String, dynamic>);
    } on TypeError {
      throw const BadResponseException(
        'Collection record: invalid field type.',
      );
    } on FormatException {
      throw const BadResponseException('Collection record: invalid JSON data.');
    }
  }
}
