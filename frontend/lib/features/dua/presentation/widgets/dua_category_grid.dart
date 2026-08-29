import 'package:flutter/material.dart';

import '../../domain/entities/category_entity.dart';
import 'dua_category_card.dart';

class DuaCategoryGrid extends StatelessWidget {
  final List<CategoryEntity> categories;
  final ValueChanged<CategoryEntity> onCategoryTap;
  final int crossAxisCount;

  const DuaCategoryGrid({
    super.key,
    required this.categories,
    required this.onCategoryTap,
    this.crossAxisCount = 4,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: categories.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 0.85,
      ),
      itemBuilder: (context, index) {
        final category = categories[index];
        return DuaCategoryCard(
          category: category,
          compact: false,
          onTap: () => onCategoryTap(category),
        );
      },
    );
  }
}
