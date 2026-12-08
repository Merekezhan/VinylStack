class AppSettings {
  const AppSettings({
    this.displayName = 'Vinyl Lover',
    this.isDarkMode = false,
    this.photoPath,
  });

  final String displayName;
  final bool isDarkMode;
  final String? photoPath;

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    return AppSettings(
      displayName: json['displayName'] as String? ?? 'Vinyl Lover',
      isDarkMode: json['isDarkMode'] as bool? ?? false,
      photoPath: json['photoPath'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'displayName': displayName,
      'isDarkMode': isDarkMode,
      'photoPath': photoPath,
    };
  }

  AppSettings copyWith({
    String? displayName,
    bool? isDarkMode,
    String? photoPath,
    bool clearPhoto = false,
  }) {
    return AppSettings(
      displayName: displayName ?? this.displayName,
      isDarkMode: isDarkMode ?? this.isDarkMode,
      photoPath: clearPhoto ? null : photoPath ?? this.photoPath,
    );
  }
}
