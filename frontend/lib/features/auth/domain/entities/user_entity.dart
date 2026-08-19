class UserEntity {
  final String id;
  final String name;
  final String email;
  final String? gender;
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
