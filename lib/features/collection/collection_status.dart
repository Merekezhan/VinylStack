enum CollectionStatus {
  inRotation('in_rotation', 'In Rotation'),
  wishlist('wishlist', 'Wishlist'),
  unopened('unopened', 'Unopened'),
  archived('archived', 'Archived');

  const CollectionStatus(this.value, this.label);

  final String value;
  final String label;

  static CollectionStatus fromJson(String value) {
    return CollectionStatus.values.firstWhere(
      (status) => status.value == value,
      orElse: () => throw FormatException('Unknown collection status: $value'),
    );
  }
}
