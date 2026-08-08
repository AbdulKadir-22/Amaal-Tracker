import 'package:flutter_test/flutter_test.dart';
import 'package:amaal_tracker/constants/enums/gender.dart';
import 'package:amaal_tracker/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:amaal_tracker/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:amaal_tracker/features/auth/domain/usecases/login_usecase.dart';
import 'package:amaal_tracker/features/auth/domain/usecases/request_password_reset_usecase.dart';
import 'package:amaal_tracker/features/auth/domain/usecases/reset_password_usecase.dart';
import 'package:amaal_tracker/features/auth/domain/usecases/signup_usecase.dart';
import 'package:amaal_tracker/features/auth/domain/usecases/social_login_usecase.dart';
import 'package:amaal_tracker/features/auth/domain/usecases/verify_email_usecase.dart';
import 'package:amaal_tracker/features/auth/domain/usecases/resend_verification_code_usecase.dart';
import 'package:amaal_tracker/features/auth/domain/usecases/complete_profile_usecase.dart';
import 'package:amaal_tracker/features/auth/presentation/providers/auth_state_provider.dart';

void main() {
  group('Auth Clean Architecture & State Tests', () {
    late MockAuthRemoteDataSource dataSource;
    late AuthRepositoryImpl repository;
    late LoginUseCase loginUseCase;
    late SignUpUseCase signUpUseCase;
    late SocialLoginUseCase socialLoginUseCase;
    late VerifyEmailUseCase verifyEmailUseCase;
    late ResendVerificationCodeUseCase resendVerificationCodeUseCase;
    late RequestPasswordResetUseCase requestPasswordResetUseCase;
    late ResetPasswordUseCase resetPasswordUseCase;
    late CompleteProfileUseCase completeProfileUseCase;
    late AuthNotifier authNotifier;

    setUp(() {
      dataSource = MockAuthRemoteDataSource();
      repository = AuthRepositoryImpl(remoteDataSource: dataSource);
      loginUseCase = LoginUseCase(repository);
      signUpUseCase = SignUpUseCase(repository);
      socialLoginUseCase = SocialLoginUseCase(repository);
      verifyEmailUseCase = VerifyEmailUseCase(repository);
      resendVerificationCodeUseCase = ResendVerificationCodeUseCase(repository);
      requestPasswordResetUseCase = RequestPasswordResetUseCase(repository);
      resetPasswordUseCase = ResetPasswordUseCase(repository);
      completeProfileUseCase = CompleteProfileUseCase(repository);

      authNotifier = AuthNotifier(
        loginUseCase: loginUseCase,
        signUpUseCase: signUpUseCase,
        socialLoginUseCase: socialLoginUseCase,
        verifyEmailUseCase: verifyEmailUseCase,
        resendVerificationCodeUseCase: resendVerificationCodeUseCase,
        requestPasswordResetUseCase: requestPasswordResetUseCase,
        resetPasswordUseCase: resetPasswordUseCase,
        completeProfileUseCase: completeProfileUseCase,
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

    test('Successful Request Password Reset completes', () async {
      final success = await authNotifier.requestPasswordReset(
        email: 'user@test.com',
      );

      expect(success, isTrue);
      expect(authNotifier.state, isA<AuthInitial>());
    });

    test('Request Password Reset with non-existent email transitions to AuthError', () async {
      final success = await authNotifier.requestPasswordReset(
        email: 'notfound@test.com',
      );

      expect(success, isFalse);
      expect(authNotifier.state, isA<AuthError>());
    });

    test('Successful Reset Password completes', () async {
      final success = await authNotifier.resetPassword(
        email: 'user@test.com',
        newPassword: 'newPassword123',
        confirmPassword: 'newPassword123',
      );

      expect(success, isTrue);
      expect(authNotifier.state, isA<AuthInitial>());
    });

    test('Reset Password with password mismatch transitions to AuthError', () async {
      final success = await authNotifier.resetPassword(
        email: 'user@test.com',
        newPassword: 'newPassword123',
        confirmPassword: 'mismatchedPassword',
      );

      expect(success, isFalse);
      expect(authNotifier.state, isA<AuthError>());
    });

    test('Successful completeProfile transitions to AuthAuthenticated', () async {
      final success = await authNotifier.completeProfile(gender: Gender.male);

      expect(success, isTrue);
      expect(authNotifier.state, isA<AuthAuthenticated>());
    });
  });
}

