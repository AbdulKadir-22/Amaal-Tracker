import '../../../../constants/enums/gender.dart';

class GuestProfileEntity {
  final String name;
  final Gender? gender;
  final bool isComplete;
  final DateTime? createdAt;

  const GuestProfileEntity({
    required this.name,
    this.gender,
    this.isComplete = false,
    this.createdAt,
  });

  GuestProfileEntity copyWith({
    String? name,
    Gender? gender,
    bool? isComplete,
    DateTime? createdAt,
  }) {
    return GuestProfileEntity(
      name: name ?? this.name,
      gender: gender ?? this.gender,
      isComplete: isComplete ?? this.isComplete,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

