class NaflStepEntity {
  final int stepNumber;
  final String title;
  final String subtitle;

  const NaflStepEntity({
    required this.stepNumber,
    required this.title,
    required this.subtitle,
  });

  Map<String, dynamic> toJson() => {
        'stepNumber': stepNumber,
        'title': title,
        'subtitle': subtitle,
      };

  factory NaflStepEntity.fromJson(Map<String, dynamic> json) => NaflStepEntity(
        stepNumber: json['stepNumber'] as int,
        title: json['title'] as String,
        subtitle: json['subtitle'] as String,
      );
}

class NaflPrayerEntity {
  final String id;
  final String name;
  final String shortDescription;
  final String iconKey;
  final String recommendationLabel;
  final String categoryLabel;
  final String bestTimeTitle;
  final String? bestTimeExample;
  final String rakatLabel;
  final int minRakat;
  final int maxRakat;
  final int defaultRakat;
  final int rakatStep;
  final String virtuesText;
  final String scholarlyNote;
  final List<NaflStepEntity> howToPray;
  final String fullGuide;
  final int sortOrder;

  const NaflPrayerEntity({
    required this.id,
    required this.name,
    required this.shortDescription,
    required this.iconKey,
    required this.recommendationLabel,
    this.categoryLabel = 'Nafl Prayer',
    required this.bestTimeTitle,
    this.bestTimeExample,
    required this.rakatLabel,
    required this.minRakat,
    required this.maxRakat,
    required this.defaultRakat,
    this.rakatStep = 2,
    required this.virtuesText,
    required this.scholarlyNote,
    required this.howToPray,
    required this.fullGuide,
    required this.sortOrder,
  });
}
