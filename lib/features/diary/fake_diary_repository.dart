import '../../core/api/api_exception.dart';
import 'diary_entry.dart';
import 'diary_repository.dart';

class FakeDiaryRepository implements DiaryRepository {
  ApiException? failure;

  List<DiaryEntry> _entries = [];

  void _checkFailure() {
    final error = failure;

    if (error != null) {
      throw error;
    }
  }

  @override
  Future<List<DiaryEntry>> getAll() async {
    _checkFailure();

    return List.unmodifiable(_entries);
  }

  @override
  Future<void> saveAll(List<DiaryEntry> entries) async {
    _checkFailure();

    _entries = List.of(entries);
  }
}
