class CategoryEntity {
  final String id;
  final String name;
  final String iconKey;
  final int duaCount;
  final bool isPopular;

  const CategoryEntity({
    required this.id,
    required this.name,
    required this.iconKey,
    this.duaCount = 0,
    this.isPopular = false,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CategoryEntity && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
