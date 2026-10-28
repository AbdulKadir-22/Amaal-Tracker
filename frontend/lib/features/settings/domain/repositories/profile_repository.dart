import '../../../../constants/enums/gender.dart';
import '../../domain/entities/user_profile_entity.dart';

abstract class ProfileRepository {
  Future<UserProfileEntity?> getProfile();
  Future<UserProfileEntity> updateProfile({
    String? name,
    Gender? gender,
    DateTime? dateOfBirth,
    String? country,
  });
}
