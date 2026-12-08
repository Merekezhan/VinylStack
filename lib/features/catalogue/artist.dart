import '../../core/api/json_reader.dart';

class Artist {
  const Artist({required this.id, required this.name, this.disambiguation});

  final String id;
  final String name;
  final String? disambiguation;

  factory Artist.fromJson(Map<String, dynamic> json) {
    final reader = JsonReader(json, 'artist');

    return Artist(
      id: reader.string('id'),
      name: reader.string('name'),
      disambiguation: reader.optionalString('disambiguation'),
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name, 'disambiguation': disambiguation};
  }

  Artist copyWith({String? id, String? name, String? disambiguation}) {
    return Artist(
      id: id ?? this.id,
      name: name ?? this.name,
      disambiguation: disambiguation ?? this.disambiguation,
    );
  }
}
