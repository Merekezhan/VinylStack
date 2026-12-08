import '../../core/api/json_reader.dart';

class ReleaseGroup {
  const ReleaseGroup({required this.id, required this.title, this.primaryType});

  final String id;
  final String title;
  final String? primaryType;

  factory ReleaseGroup.fromJson(Map<String, dynamic> json) {
    final reader = JsonReader(json, 'release-group');

    return ReleaseGroup(
      id: reader.string('id'),
      title: reader.string('title'),
      primaryType: reader.optionalString('primary-type'),
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'title': title, 'primary-type': primaryType};
  }

  ReleaseGroup copyWith({String? id, String? title, String? primaryType}) {
    return ReleaseGroup(
      id: id ?? this.id,
      title: title ?? this.title,
      primaryType: primaryType ?? this.primaryType,
    );
  }
}
