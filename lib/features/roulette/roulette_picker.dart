import 'dart:math';

import '../collection/collection_item.dart';

class RoulettePicker {
  RoulettePicker({Random? random}) : _random = random ?? Random();

  final Random _random;

  List<CollectionItem> eligibleItems(List<CollectionItem> items) {
    return List.unmodifiable(items.where((item) => item.isOwned));
  }

  CollectionItem? pick(List<CollectionItem> items, {String? previousId}) {
    final eligible = eligibleItems(items);

    if (eligible.isEmpty) {
      return null;
    }

    final alternatives = eligible
        .where((item) => item.id != previousId)
        .toList();

    final candidates = alternatives.isEmpty ? eligible : alternatives;

    return candidates[_random.nextInt(candidates.length)];
  }
}
