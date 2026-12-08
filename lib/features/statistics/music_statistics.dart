import '../collection/collection_item.dart';
import '../collection/collection_status.dart';
import '../diary/diary_entry.dart';
import '../diary/listening_mood.dart';

abstract final class MusicStatistics {
  static Map<CollectionStatus, int> statusCounts(List<CollectionItem> items) {
    return {
      for (final status in CollectionStatus.values)
        status: items.where((item) => item.status == status).length,
    };
  }

  static Map<String, int> topArtists(List<CollectionItem> items) {
    final counts = <String, int>{};

    for (final item in items) {
      final artist = item.artist.trim();

      if (artist.isEmpty) continue;

      counts[artist] = (counts[artist] ?? 0) + 1;
    }

    final sorted = counts.entries.toList()
      ..sort((a, b) {
        final result = b.value.compareTo(a.value);

        return result == 0 ? a.key.compareTo(b.key) : result;
      });

    return Map.fromEntries(sorted.take(5));
  }

  static Map<ListeningMood, int> moodCounts(List<DiaryEntry> entries) {
    return {
      for (final mood in ListeningMood.values)
        mood: entries.where((entry) => entry.mood == mood).length,
    };
  }

  static String mostPlayedAlbum(List<DiaryEntry> entries) {
    if (entries.isEmpty) {
      return 'Not available yet';
    }

    final counts = <String, int>{};

    for (final entry in entries) {
      final key = '${entry.albumTitle} — ${entry.artist}';

      counts[key] = (counts[key] ?? 0) + 1;
    }

    final sorted = counts.entries.toList()
      ..sort((a, b) {
        final result = b.value.compareTo(a.value);

        return result == 0 ? a.key.compareTo(b.key) : result;
      });

    return sorted.first.key;
  }
}
