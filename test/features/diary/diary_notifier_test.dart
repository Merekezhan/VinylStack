import 'package:flutter_test/flutter_test.dart';
import 'package:vinylstack/core/api/api_exception.dart';
import 'package:vinylstack/features/diary/diary_entry.dart';
import 'package:vinylstack/features/diary/diary_notifier.dart';
import 'package:vinylstack/features/diary/fake_diary_repository.dart';
import 'package:vinylstack/features/diary/listening_mood.dart';

void main() {
  late FakeDiaryRepository repository;
  late DiaryNotifier notifier;

  final sample = DiaryEntry(
    id: '',
    collectionItemId: '1',
    albumTitle: '25',
    artist: 'Adele',
    listenedAt: DateTime(2026, 12, 8),
    mood: ListeningMood.relaxed,
    notes: 'A peaceful evening.',
  );

  setUp(() {
    repository = FakeDiaryRepository();
    notifier = DiaryNotifier(repository);
  });

  tearDown(() {
    notifier.dispose();
  });

  test('loads empty diary', () async {
    await notifier.load();

    expect(notifier.entries, isEmpty);
    expect(notifier.error, isNull);
  });

  test('adds listening session', () async {
    final saved = await notifier.add(sample);

    expect(saved, isTrue);
    expect(notifier.totalSessions, 1);
    expect(notifier.entries.first.albumTitle, '25');
  });

  test('updates existing memory', () async {
    await notifier.add(sample);

    final updated = notifier.entries.first.copyWith(notes: 'Updated memory.');

    await notifier.update(updated);

    expect(notifier.entries.first.notes, 'Updated memory.');
  });

  test('deletes listening session', () async {
    await notifier.add(sample);

    final id = notifier.entries.first.id;

    await notifier.delete(id);

    expect(notifier.entries, isEmpty);
  });

  test('counts unique records', () async {
    await notifier.add(sample);
    await notifier.add(sample);

    expect(notifier.totalSessions, 2);
    expect(notifier.uniqueRecords, 1);
  });

  test('handles repository failure', () async {
    repository.failure = const NoConnectionException();

    await notifier.load();

    expect(notifier.error, isA<NoConnectionException>());
  });

  test('JSON round-trip preserves diary entry', () {
    final restored = DiaryEntry.fromJson(sample.toJson());

    expect(restored.toJson(), sample.toJson());
  });

  test('rejects invalid mood', () {
    final json = sample.toJson();
    json['mood'] = 'invalid';

    expect(() => DiaryEntry.fromJson(json), throwsA(isA<FormatException>()));
  });
}
