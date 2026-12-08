import 'package:flutter/foundation.dart';

import '../collection/collection_item.dart';
import 'roulette_picker.dart';

class RouletteNotifier extends ChangeNotifier {
  RouletteNotifier(this._picker);

  final RoulettePicker _picker;

  CollectionItem? _selected;
  CollectionItem? _pending;

  bool _isSpinning = false;

  CollectionItem? get selected => _selected;

  bool get isSpinning => _isSpinning;

  int availableCount(List<CollectionItem> items) {
    return _picker.eligibleItems(items).length;
  }

  bool startSpin(List<CollectionItem> items) {
    if (_isSpinning) {
      return false;
    }

    final result = _picker.pick(items, previousId: _selected?.id);

    if (result == null) {
      return false;
    }

    _pending = result;
    _isSpinning = true;

    notifyListeners();

    return true;
  }

  void finishSpin() {
    if (!_isSpinning) {
      return;
    }

    _selected = _pending;
    _pending = null;
    _isSpinning = false;

    notifyListeners();
  }

  void cancelSpin() {
    _pending = null;
    _isSpinning = false;

    notifyListeners();
  }

  void reset() {
    _selected = null;
    _pending = null;
    _isSpinning = false;

    notifyListeners();
  }
}
