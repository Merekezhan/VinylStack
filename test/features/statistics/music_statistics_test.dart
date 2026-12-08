import 'package:flutter_test/flutter_test.dart';
import 'package:vinylstack/features/collection/collection_status.dart';
import 'package:vinylstack/features/collection/fake_collection_repository.dart';
import 'package:vinylstack/features/diary/diary_entry.dart';
import 'package:vinylstack/features/diary/listening_mood.dart';
import 'package:vinylstack/features/statistics/music_statistics.dart';

void main() {
  final sample = DiaryEntry(
    id: '1',
    collectionItemId: '1',
    albumTitle: '25',
    artist: 'Adele',
    listenedAt: DateTime(2026, 12, 8),
    mood: ListeningMood.relaxed,
    notes: '',
  );

  test('calculates collection status counts', () async {
    final repository = FakeCollectionRepository();
    final items = await repository.getAll();

    final counts = MusicStatistics.statusCounts(items);

    expect(counts[CollectionStatus.inRotation], 1);
    expect(counts[CollectionStatus.wishlist], 1);
    expect(counts[CollectionStatus.unopened], 1);
    expect(counts[CollectionStatus.archived], 0);
  });

  test('handles empty collection', () {
    final counts = MusicStatistics.statusCounts([]);

    expect(counts.values.every((value) => value == 0), isTrue);

    expect(MusicStatistics.topArtists([]), isEmpty);
  });

  test('calculates top artists', () async {
    final repository = FakeCollectionRepository();
    final items = await repository.getAll();

    final repeated = items.first.copyWith(id: '4');

    final artists = MusicStatistics.topArtists([...items, repeated]);

    expect(artists.keys.first, 'Adele');
    expect(artists['Adele'], 2);
  });

  test('calculates listening moods', () {
    final entries = [
      sample,
      sample.copyWith(id: '2', mood: ListeningMood.happy),
      sample.copyWith(id: '3'),
    ];

    final moods = MusicStatistics.moodCounts(entries);

    expect(moods[ListeningMood.relaxed], 2);
    expect(moods[ListeningMood.happy], 1);
  });

  test('finds most played album', () {
    final entries = [
      sample,
      sample.copyWith(id: '2'),
      sample.copyWith(id: '3', albumTitle: 'AM', artist: 'Arctic Monkeys'),
    ];

    expect(MusicStatistics.mostPlayedAlbum(entries), '25 — Adele');
  });

  test('handles empty listening history', () {
    expect(MusicStatistics.mostPlayedAlbum([]), 'Not available yet');
  });
}
