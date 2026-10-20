import '../../../../constants/enums/gender.dart';

class UserProfileEntity {
  final String id;
  final String name;
  final String email;
  final Gender? gender;
  final DateTime? dateOfBirth;
  final String? country;
  final bool isVerified;
  final DateTime createdAt;

  const UserProfileEntity({
    required this.id,
    required this.name,
    required this.email,
    this.gender,
    this.dateOfBirth,
    this.country,
    this.isVerified = false,
    required this.createdAt,
  });

  UserProfileEntity copyWith({
    String? id,
    String? name,
    String? email,
    Gender? gender,
    DateTime? dateOfBirth,
    String? country,
    bool? isVerified,
    DateTime? createdAt,
  }) {
    return UserProfileEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      gender: gender ?? this.gender,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      country: country ?? this.country,
      isVerified: isVerified ?? this.isVerified,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
