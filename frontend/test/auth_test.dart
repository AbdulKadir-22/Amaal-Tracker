import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:frontend/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:frontend/features/auth/domain/usecases/login_usecase.dart';
import 'package:frontend/features/auth/domain/usecases/signup_usecase.dart';
import 'package:frontend/features/auth/domain/usecases/social_login_usecase.dart';
import 'package:frontend/features/auth/domain/usecases/verify_email_usecase.dart';
import 'package:frontend/features/auth/domain/usecases/resend_verification_code_usecase.dart';
import 'package:frontend/features/auth/presentation/providers/auth_state_provider.dart';

void main() {
  group('Auth Clean Architecture & State Tests', () {
    late MockAuthRemoteDataSource dataSource;
    late AuthRepositoryImpl repository;
    late LoginUseCase loginUseCase;
    late SignUpUseCase signUpUseCase;
    late SocialLoginUseCase socialLoginUseCase;
    late VerifyEmailUseCase verifyEmailUseCase;
    late ResendVerificationCodeUseCase resendVerificationCodeUseCase;
    late AuthNotifier authNotifier;

    setUp(() {
      dataSource = MockAuthRemoteDataSource();
      repository = AuthRepositoryImpl(remoteDataSource: dataSource);
      loginUseCase = LoginUseCase(repository);
      signUpUseCase = SignUpUseCase(repository);
      socialLoginUseCase = SocialLoginUseCase(repository);
      verifyEmailUseCase = VerifyEmailUseCase(repository);
      resendVerificationCodeUseCase = ResendVerificationCodeUseCase(repository);

      authNotifier = AuthNotifier(
        loginUseCase: loginUseCase,
        signUpUseCase: signUpUseCase,
        socialLoginUseCase: socialLoginUseCase,
        verifyEmailUseCase: verifyEmailUseCase,
        resendVerificationCodeUseCase: resendVerificationCodeUseCase,
      );
    });

    test('Initial state is AuthInitial', () {
      expect(authNotifier.state, isA<AuthInitial>());
    });

    test('Successful Login transitions to AuthAuthenticated', () async {
      final success = await authNotifier.login(
        email: 'user@test.com',
        password: 'password123',
      );

      expect(success, isTrue);
      expect(authNotifier.state, isA<AuthAuthenticated>());
      final authUser = (authNotifier.state as AuthAuthenticated).user;
      expect(authUser.email, equals('user@test.com'));
    });

    test('Failed Login transitions to AuthError', () async {
      final success = await authNotifier.login(
        email: 'error@test.com',
        password: 'password123',
      );

      expect(success, isFalse);
      expect(authNotifier.state, isA<AuthError>());
    });

    test('Successful SignUp completes', () async {
      final success = await authNotifier.signUp(
        name: 'Ahmad Developer',
        email: 'ahmad@amaal.app',
        password: 'password123',
        confirmPassword: 'password123',
      );

      expect(success, isTrue);
    });

    test('SignUp password mismatch throws validation error', () async {
      final success = await authNotifier.signUp(
        name: 'Ahmad Developer',
        email: 'ahmad@amaal.app',
        password: 'password123',
        confirmPassword: 'differentPassword',
      );

      expect(success, isFalse);
      expect(authNotifier.state, isA<AuthError>());
      final errorState = authNotifier.state as AuthError;
      expect(errorState.message, contains('match'));
    });

    test('Successful Email Verification transitions to AuthAuthenticated', () async {
      final success = await authNotifier.verifyEmail(
        email: 'abdulkadir@example.com',
        code: '123456',
      );

      expect(success, isTrue);
      expect(authNotifier.state, isA<AuthAuthenticated>());
      final authUser = (authNotifier.state as AuthAuthenticated).user;
      expect(authUser.email, equals('abdulkadir@example.com'));
    });

    test('Invalid 6-digit verification code transitions to AuthError', () async {
      final success = await authNotifier.verifyEmail(
        email: 'abdulkadir@example.com',
        code: '000000',
      );

      expect(success, isFalse);
      expect(authNotifier.state, isA<AuthError>());
    });

    test('Resend verification code succeeds', () async {
      final success = await authNotifier.resendVerificationCode(
        email: 'abdulkadir@example.com',
      );

      expect(success, isTrue);
    });
  });
}
