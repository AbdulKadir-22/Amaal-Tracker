import '../../../../constants/enums/gender.dart';

class UserEntity {
  final String id;
  final String name;
  final String email;
  final Gender? gender;
  final bool isVerified;
  final DateTime createdAt;

  const UserEntity({
    required this.id,
    required this.name,
    required this.email,
    this.gender,
    this.isVerified = false,
    required this.createdAt,
  });
}
