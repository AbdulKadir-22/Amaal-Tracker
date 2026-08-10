import '../../../../constants/enums/gender.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;

  AuthRepositoryImpl({required this.remoteDataSource});

  @override
  Future<UserEntity> login({
    required String email,
    required String password,
  }) async {
    return await remoteDataSource.login(
      email: email,
      password: password,
    );
  }

  @override
  Future<UserEntity> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    return await remoteDataSource.signUp(
      name: name,
      email: email,
      password: password,
    );
  }

  @override
  Future<UserEntity> loginWithGoogle() async {
    return await remoteDataSource.loginWithGoogle();
  }

  @override
  Future<UserEntity> verifyEmail({
    required String email,
    required String code,
    bool isPasswordReset = false,
  }) async {
    return await remoteDataSource.verifyEmail(
      email: email,
      code: code,
      isPasswordReset: isPasswordReset,
    );
  }

  @override
  Future<void> resendVerificationCode({
    required String email,
  }) async {
    return await remoteDataSource.resendVerificationCode(
      email: email,
    );
  }

  @override
  Future<void> requestPasswordReset({
    required String email,
  }) async {
    return await remoteDataSource.requestPasswordReset(
      email: email,
    );
  }

  @override
  Future<void> resetPassword({
    required String email,
    required String newPassword,
  }) async {
    return await remoteDataSource.resetPassword(
      email: email,
      newPassword: newPassword,
    );
  }

  @override
  Future<UserEntity> completeProfile({
    required Gender gender,
  }) async {
    return await remoteDataSource.completeProfile(
      gender: gender.value,
    );
  }
}

