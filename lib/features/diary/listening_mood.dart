enum ListeningMood {
  happy('Happy', '😊'),
  relaxed('Relaxed', '☕'),
  nostalgic('Nostalgic', '🤎'),
  energetic('Energetic', '⚡'),
  sad('Sad', '🌧️'),
  focused('Focused', '📚');

  const ListeningMood(this.label, this.emoji);

  final String label;
  final String emoji;

  static ListeningMood fromJson(String value) {
    return ListeningMood.values.firstWhere(
      (mood) => mood.name == value,
      orElse: () => throw FormatException('Invalid listening mood: $value'),
    );
  }
}
