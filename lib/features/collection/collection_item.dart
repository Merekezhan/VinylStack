import 'collection_status.dart';

class CollectionItem {
  const CollectionItem({
    required this.id,
    required this.releaseId,
    required this.releaseGroupId,
    required this.albumTitle,
    required this.artist,
    required this.releaseYear,
    required this.pressing,
    required this.status,
    this.rating,
    this.boughtAt,
    this.review,
    this.coverUrl,
    this.createdAt,
  });

  final String id;
  final String releaseId;
  final String releaseGroupId;
  final String albumTitle;
  final String artist;
  final String releaseYear;
  final String pressing;
  final CollectionStatus status;
  final double? rating;
  final DateTime? boughtAt;
  final String? review;
  final String? coverUrl;
  final DateTime? createdAt;

  factory CollectionItem.fromJson(Map<String, dynamic> json) {
    return CollectionItem(
      id: json['id'] as String,
      releaseId: json['releaseId'] as String,
      releaseGroupId: json['releaseGroupId'] as String,
      albumTitle: json['albumTitle'] as String,
      artist: json['artist'] as String,
      releaseYear: json['releaseYear'] as String,
      pressing: json['pressing'] as String,
      status: CollectionStatus.fromJson(json['status'] as String),
      rating: (json['rating'] as num?)?.toDouble(),
      boughtAt: _parseDate(json['boughtAt']),
      review: json['review'] as String?,
      coverUrl: json['coverUrl'] as String?,
      createdAt: _parseDate(json['createdAt']),
    );
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null || value == '') {
      return null;
    }

    if (value is num) {
      final timestamp = value.toInt();

      return DateTime.fromMillisecondsSinceEpoch(
        timestamp.abs() < 100000000000 ? timestamp * 1000 : timestamp,
        isUtc: true,
      );
    }

    if (value is String) {
      return DateTime.parse(value);
    }

    throw const FormatException('Invalid date format.');
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'releaseId': releaseId,
      'releaseGroupId': releaseGroupId,
      'albumTitle': albumTitle,
      'artist': artist,
      'releaseYear': releaseYear,
      'pressing': pressing,
      'status': status.value,
      'rating': rating,
      'boughtAt': boughtAt?.toIso8601String(),
      'review': review,
      'coverUrl': coverUrl,
      'createdAt': createdAt?.toIso8601String(),
    };
  }

  bool get isWishlist {
    return status == CollectionStatus.wishlist;
  }

  bool get isOwned {
    return status != CollectionStatus.wishlist;
  }

  bool get isFavorite {
    return (rating ?? 0) >= 4;
  }

  CollectionItem copyWith({
    String? id,
    String? releaseId,
    String? releaseGroupId,
    String? albumTitle,
    String? artist,
    String? releaseYear,
    String? pressing,
    CollectionStatus? status,
    double? rating,
    DateTime? boughtAt,
    String? review,
    String? coverUrl,
    DateTime? createdAt,
    bool clearRating = false,
    bool clearBoughtAt = false,
    bool clearReview = false,
    bool clearCoverUrl = false,
  }) {
    return CollectionItem(
      id: id ?? this.id,
      releaseId: releaseId ?? this.releaseId,
      releaseGroupId: releaseGroupId ?? this.releaseGroupId,
      albumTitle: albumTitle ?? this.albumTitle,
      artist: artist ?? this.artist,
      releaseYear: releaseYear ?? this.releaseYear,
      pressing: pressing ?? this.pressing,
      status: status ?? this.status,
      rating: clearRating ? null : rating ?? this.rating,
      boughtAt: clearBoughtAt ? null : boughtAt ?? this.boughtAt,
      review: clearReview ? null : review ?? this.review,
      coverUrl: clearCoverUrl ? null : coverUrl ?? this.coverUrl,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
