import '../models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<UserModel> login({
    required String emailOrPhone,
    required String password,
  });

  Future<UserModel> signUp({
    required String name,
    required String emailOrPhone,
    required String password,
  });

  Future<UserModel> loginWithGoogle();
}

class MockAuthRemoteDataSource implements AuthRemoteDataSource {
  @override
  Future<UserModel> login({
    required String emailOrPhone,
    required String password,
  }) async {
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 1200));

    if (emailOrPhone.toLowerCase() == 'error@test.com') {
      throw Exception('Invalid email or password. Please try again.');
    }

    final nameFromEmail = emailOrPhone.contains('@')
        ? emailOrPhone.split('@').first
        : emailOrPhone;
    final formattedName = nameFromEmail.isNotEmpty
        ? nameFromEmail[0].toUpperCase() + nameFromEmail.substring(1)
        : 'User';

    return UserModel(
      id: 'usr_${DateTime.now().millisecondsSinceEpoch}',
      name: formattedName,
      email: emailOrPhone.contains('@') ? emailOrPhone : '$emailOrPhone@amaal.app',
      createdAt: DateTime.now(),
    );
  }

  @override
  Future<UserModel> signUp({
    required String name,
    required String emailOrPhone,
    required String password,
  }) async {
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 1200));

    if (emailOrPhone.toLowerCase() == 'existing@test.com') {
      throw Exception('An account with this email already exists.');
    }

    return UserModel(
      id: 'usr_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      email: emailOrPhone.contains('@') ? emailOrPhone : '$emailOrPhone@amaal.app',
      createdAt: DateTime.now(),
    );
  }

  @override
  Future<UserModel> loginWithGoogle() async {
    // Simulate Google Sign-In network delay
    await Future.delayed(const Duration(milliseconds: 1000));

    return UserModel(
      id: 'google_${DateTime.now().millisecondsSinceEpoch}',
      name: 'Google User',
      email: 'user.google@gmail.com',
      createdAt: DateTime.now(),
    );
  }
}
