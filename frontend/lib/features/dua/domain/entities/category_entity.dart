class CategoryEntity {
  final int id;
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
}
