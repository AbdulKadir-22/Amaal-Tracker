import 'package:flutter/material.dart';

import '../../domain/entities/category_entity.dart';
import 'dua_category_card.dart';

class DuaCategoryGrid extends StatelessWidget {
  final List<CategoryEntity> categories;
  final ValueChanged<CategoryEntity> onCategoryTap;

  const DuaCategoryGrid({
    super.key,
    required this.categories,
    required this.onCategoryTap,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Use 3 columns on narrow screens (< 360 logical px) and 4 on wider
        final crossAxisCount = constraints.maxWidth < 360 ? 3 : 4;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: categories.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            childAspectRatio: 0.82,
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
      },
    );
  }
}
