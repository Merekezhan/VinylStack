import 'listening_mood.dart';

class DiaryEntry {
  const DiaryEntry({
    required this.id,
    required this.collectionItemId,
    required this.albumTitle,
    required this.artist,
    required this.listenedAt,
    required this.mood,
    required this.notes,
    this.coverUrl,
  });

  final String id;
  final String collectionItemId;
  final String albumTitle;
  final String artist;
  final DateTime listenedAt;
  final ListeningMood mood;
  final String notes;
  final String? coverUrl;

  factory DiaryEntry.fromJson(Map<String, dynamic> json) {
    return DiaryEntry(
      id: json['id'] as String,
      collectionItemId: json['collectionItemId'] as String,
      albumTitle: json['albumTitle'] as String,
      artist: json['artist'] as String,
      listenedAt: DateTime.parse(json['listenedAt'] as String),
      mood: ListeningMood.fromJson(json['mood'] as String),
      notes: json['notes'] as String,
      coverUrl: json['coverUrl'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'collectionItemId': collectionItemId,
      'albumTitle': albumTitle,
      'artist': artist,
      'listenedAt': listenedAt.toIso8601String(),
      'mood': mood.name,
      'notes': notes,
      'coverUrl': coverUrl,
    };
  }

  String get moodLabel => '${mood.emoji} ${mood.label}';

  DiaryEntry copyWith({
    String? id,
    String? collectionItemId,
    String? albumTitle,
    String? artist,
    DateTime? listenedAt,
    ListeningMood? mood,
    String? notes,
    String? coverUrl,
  }) {
    return DiaryEntry(
      id: id ?? this.id,
      collectionItemId: collectionItemId ?? this.collectionItemId,
      albumTitle: albumTitle ?? this.albumTitle,
      artist: artist ?? this.artist,
      listenedAt: listenedAt ?? this.listenedAt,
      mood: mood ?? this.mood,
      notes: notes ?? this.notes,
      coverUrl: coverUrl ?? this.coverUrl,
    );
  }
}
