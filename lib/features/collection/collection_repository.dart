import 'collection_item.dart';

abstract interface class CollectionRepository {
  Future<List<CollectionItem>> getAll();

  Future<CollectionItem> getById(String id);

  Future<CollectionItem> create(CollectionItem item);

  Future<CollectionItem> update(CollectionItem item);

  Future<void> delete(String id);
}
