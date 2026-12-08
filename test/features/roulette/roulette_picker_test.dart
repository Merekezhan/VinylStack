import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:vinylstack/features/collection/collection_status.dart';
import 'package:vinylstack/features/collection/fake_collection_repository.dart';
import 'package:vinylstack/features/roulette/roulette_picker.dart';

void main() {
  late RoulettePicker picker;

  setUp(() {
    picker = RoulettePicker(random: Random(42));
  });

  test('returns null for empty collection', () {
    expect(picker.pick([]), isNull);
  });

  test('excludes wishlist items', () async {
    final repository = FakeCollectionRepository();
    final items = await repository.getAll();

    final eligible = picker.eligibleItems(items);

    expect(eligible.length, 2);

    expect(
      eligible.every((item) => item.status != CollectionStatus.wishlist),
      isTrue,
    );
  });

  test('selects an owned record', () async {
    final repository = FakeCollectionRepository();
    final items = await repository.getAll();

    final selected = picker.pick(items);

    expect(selected, isNotNull);
    expect(selected?.isOwned, isTrue);
  });

  test('does not repeat the previous record', () async {
    final repository = FakeCollectionRepository();
    final items = await repository.getAll();

    final first = picker.pick(items);

    final second = picker.pick(items, previousId: first?.id);

    expect(first?.id, isNot(second?.id));
  });

  test('handles a single owned record', () async {
    final repository = FakeCollectionRepository();
    final items = await repository.getAll();

    final single = [items.first];

    final selected = picker.pick(single, previousId: items.first.id);

    expect(selected?.id, items.first.id);
  });
}
