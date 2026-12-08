import 'diary_entry.dart';

abstract interface class DiaryRepository {
  Future<List<DiaryEntry>> getAll();

  Future<void> saveAll(List<DiaryEntry> entries);
}
