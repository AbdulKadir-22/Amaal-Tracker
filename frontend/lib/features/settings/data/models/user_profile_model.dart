import '../../../../constants/enums/gender.dart';
import '../../domain/entities/user_profile_entity.dart';
import '../../../auth/domain/entities/user_entity.dart';

class UserProfileModel extends UserProfileEntity {
  const UserProfileModel({
    required super.id,
    required super.name,
    required super.email,
    super.gender,
    super.dateOfBirth,
    super.country,
    super.isVerified,
    required super.createdAt,
  });

  factory UserProfileModel.fromUserEntity(UserEntity user) {
    return UserProfileModel(
      id: user.id,
      name: user.name,
      email: user.email,
      gender: user.gender,
      dateOfBirth: user.dateOfBirth,
      country: user.country,
      isVerified: user.isVerified,
      createdAt: user.createdAt,
    );
  }

  factory UserProfileModel.fromJson(Map<String, dynamic> json) {
    DateTime? dob;
    if (json['date_of_birth'] != null && json['date_of_birth'] is String) {
      dob = DateTime.tryParse(json['date_of_birth'] as String);
    } else if (json['dateOfBirth'] != null && json['dateOfBirth'] is String) {
      dob = DateTime.tryParse(json['dateOfBirth'] as String);
    }

    return UserProfileModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      gender: Gender.fromString(json['gender'] as String?),
      dateOfBirth: dob,
      country: json['country'] as String?,
      isVerified: json['is_verified'] as bool? ?? json['isVerified'] as bool? ?? false,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'gender': gender?.value,
      'date_of_birth': dateOfBirth?.toIso8601String(),
      'country': country,
      'is_verified': isVerified,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
