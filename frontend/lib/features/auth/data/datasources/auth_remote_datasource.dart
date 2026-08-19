import '../models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<UserModel> login({
    required String email,
    required String password,
  });

  Future<UserModel> signUp({
    required String name,
    required String email,
    required String password,
  });

  Future<UserModel> loginWithGoogle();

  Future<UserModel> verifyEmail({
    required String email,
    required String code,
    bool isPasswordReset = false,
  });

  Future<void> resendVerificationCode({
    required String email,
  });

  Future<void> requestPasswordReset({
    required String email,
  });

  Future<void> resetPassword({
    required String email,
    required String newPassword,
  });

  Future<UserModel> completeProfile({
    required String gender,
  });
}

class MockAuthRemoteDataSource implements AuthRemoteDataSource {
  @override
  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 1200));

    if (email.toLowerCase() == 'error@test.com') {
      throw Exception('Invalid email or password. Please try again.');
    }

    final nameFromEmail = email.contains('@')
        ? email.split('@').first
        : email;
    final formattedName = nameFromEmail.isNotEmpty
        ? nameFromEmail[0].toUpperCase() + nameFromEmail.substring(1)
        : 'User';

    return UserModel(
      id: 'usr_${DateTime.now().millisecondsSinceEpoch}',
      name: formattedName,
      email: email,
      createdAt: DateTime.now(),
    );
  }

  @override
  Future<UserModel> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 1200));

    if (email.toLowerCase() == 'existing@test.com') {
      throw Exception('An account with this email already exists.');
    }

    return UserModel(
      id: 'usr_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      email: email,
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

  @override
  Future<UserModel> verifyEmail({
    required String email,
    required String code,
    bool isPasswordReset = false,
  }) async {
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 1200));

    if (code == '000000') {
      throw Exception('Invalid or expired verification code. Please try again.');
    }

    final nameFromEmail = email.contains('@') ? email.split('@').first : 'User';
    final formattedName = nameFromEmail.isNotEmpty
        ? nameFromEmail[0].toUpperCase() + nameFromEmail.substring(1)
        : 'User';

    return UserModel(
      id: 'usr_${DateTime.now().millisecondsSinceEpoch}',
      name: formattedName,
      email: email,
      createdAt: DateTime.now(),
    );
  }

  @override
  Future<void> resendVerificationCode({
    required String email,
  }) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 800));
  }

  @override
  Future<void> requestPasswordReset({
    required String email,
  }) async {
    // Simulate 2-second delay
    await Future.delayed(const Duration(seconds: 2));

    if (email.toLowerCase() == 'notfound@test.com') {
      throw Exception('Email address not found. Please check and try again.');
    }
  }

  @override
  Future<void> resetPassword({
    required String email,
    required String newPassword,
  }) async {
    // Simulate 2-second delay
    await Future.delayed(const Duration(seconds: 2));

    if (newPassword.length < 8) {
      throw Exception('Password must be at least 8 characters');
    }
  }

  @override
  Future<UserModel> completeProfile({
    required String gender,
  }) async {
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 1000));

    return UserModel(
      id: 'usr_${DateTime.now().millisecondsSinceEpoch}',
      name: 'User',
      email: 'user@example.com',
      createdAt: DateTime.now(),
    );
  }
}

