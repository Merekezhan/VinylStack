import '../../core/api/api_exception.dart';
import 'collection_item.dart';
import 'collection_repository.dart';
import 'collection_status.dart';

class FakeCollectionRepository implements CollectionRepository {
  FakeCollectionRepository({this.failure, this.delay = Duration.zero});

  ApiException? failure;
  final Duration delay;

  int _nextId = 4;

  final List<CollectionItem> _items = [
    CollectionItem(
      id: '1',
      releaseId: 'fake-1',
      releaseGroupId: 'group-1',
      albumTitle: '25',
      artist: 'Adele',
      releaseYear: '2015',
      pressing: 'UK Edition',
      status: CollectionStatus.inRotation,
      rating: 5,
      boughtAt: DateTime(2026, 11, 10),
      review: 'Beautiful vocals and timeless songs.',
      createdAt: DateTime(2026, 11, 10),
    ),
    CollectionItem(
      id: '2',
      releaseId: 'fake-3',
      releaseGroupId: '',
      albumTitle: 'Rumours',
      artist: 'Fleetwood Mac',
      releaseYear: '1977',
      pressing: 'Original Edition',
      status: CollectionStatus.wishlist,
      review: 'A must-have for my collection.',
      createdAt: DateTime(2026, 11, 15),
    ),
    CollectionItem(
      id: '3',
      releaseId: 'fake-5',
      releaseGroupId: '',
      albumTitle: 'AM',
      artist: 'Arctic Monkeys',
      releaseYear: '2013',
      pressing: 'Special Edition',
      status: CollectionStatus.unopened,
      rating: 4,
      boughtAt: DateTime(2026, 11, 20),
      createdAt: DateTime(2026, 11, 20),
    ),
  ];

  Future<void> _prepare() async {
    if (delay > Duration.zero) {
      await Future<void>.delayed(delay);
    }

    final error = failure;

    if (error != null) {
      throw error;
    }
  }

  @override
  Future<List<CollectionItem>> getAll() async {
    await _prepare();

    return List.unmodifiable(_items);
  }

  @override
  Future<CollectionItem> getById(String id) async {
    await _prepare();

    return _items.firstWhere(
      (item) => item.id == id,
      orElse: () => throw const NotFoundException(),
    );
  }

  @override
  Future<CollectionItem> create(CollectionItem item) async {
    await _prepare();

    final saved = item.copyWith(
      id: '${_nextId++}',
      createdAt: DateTime.utc(2026, 12, 8),
    );

    _items.add(saved);

    return saved;
  }

  @override
  Future<CollectionItem> update(CollectionItem item) async {
    await _prepare();

    final index = _items.indexWhere((existing) => existing.id == item.id);

    if (index == -1) {
      throw const NotFoundException();
    }

    _items[index] = item;

    return item;
  }

  @override
  Future<void> delete(String id) async {
    await _prepare();

    final index = _items.indexWhere((item) => item.id == id);

    if (index == -1) {
      throw const NotFoundException();
    }

    _items.removeAt(index);
  }
}
