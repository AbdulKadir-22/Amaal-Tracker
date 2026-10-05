import '../../domain/entities/category_entity.dart';

class CategoryModel extends CategoryEntity {
  const CategoryModel({
    required super.id,
    required super.name,
    required super.iconKey,
    super.duaCount,
    super.isPopular,
  });

  factory CategoryModel.fromMap(Map<String, dynamic> map) {
    return CategoryModel(
      id: map['id'] as int,
      name: map['name'] as String,
      iconKey: map['icon_key'] as String,
      duaCount: map['dua_count'] as int? ?? 0,
      isPopular: (map['is_popular'] as int? ?? 0) == 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'icon_key': iconKey,
      'dua_count': duaCount,
      'is_popular': isPopular ? 1 : 0,
    };
  }
}
