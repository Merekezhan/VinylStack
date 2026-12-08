class ReleaseGroup {
  const ReleaseGroup({required this.id, required this.title, this.primaryType});

  final String id;
  final String title;
  final String? primaryType;

  factory ReleaseGroup.fromJson(Map<String, dynamic> json) {
    return ReleaseGroup(
      id: json['id'] as String,
      title: json['title'] as String,
      primaryType: json['primary-type'] as String?,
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
