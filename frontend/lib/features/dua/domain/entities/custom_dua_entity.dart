enum SaveTarget {
  myDuas,
  bookmarks,
}

class CustomDuaEntity {
  final int id;
  final String? title;
  final String arabicText;
  final String? translation;
  final int? categoryId;
  final List<String> tags;
  final String? reminderTime;
  final SaveTarget saveTarget;
  final int? targetCount;
  final DateTime createdAt;

  const CustomDuaEntity({
    this.id = 0,
    this.title,
    required this.arabicText,
    this.translation,
    this.categoryId,
    this.tags = const [],
    this.reminderTime,
    this.saveTarget = SaveTarget.myDuas,
    this.targetCount,
    required this.createdAt,
  });
}
