import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/signup_usecase.dart';
import '../../domain/usecases/social_login_usecase.dart';
import '../../domain/usecases/verify_email_usecase.dart';
import '../../domain/usecases/resend_verification_code_usecase.dart';

abstract class AuthState {
  const AuthState();
}

class AuthInitial extends AuthState {
  const AuthInitial();
}

class AuthLoading extends AuthState {
  const AuthLoading();
}

class AuthAuthenticated extends AuthState {
  final UserEntity user;
  const AuthAuthenticated(this.user);
}

class AuthError extends AuthState {
  final String message;
  const AuthError(this.message);
}

class AuthNotifier extends StateNotifier<AuthState> {
  final LoginUseCase _loginUseCase;
  final SignUpUseCase _signUpUseCase;
  final SocialLoginUseCase _socialLoginUseCase;
  final VerifyEmailUseCase _verifyEmailUseCase;
  final ResendVerificationCodeUseCase _resendVerificationCodeUseCase;

  AuthNotifier({
    required LoginUseCase loginUseCase,
    required SignUpUseCase signUpUseCase,
    required SocialLoginUseCase socialLoginUseCase,
    required VerifyEmailUseCase verifyEmailUseCase,
    required ResendVerificationCodeUseCase resendVerificationCodeUseCase,
  })  : _loginUseCase = loginUseCase,
        _signUpUseCase = signUpUseCase,
        _socialLoginUseCase = socialLoginUseCase,
        _verifyEmailUseCase = verifyEmailUseCase,
        _resendVerificationCodeUseCase = resendVerificationCodeUseCase,
        super(const AuthInitial());

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    state = const AuthLoading();
    try {
      final user = await _loginUseCase.execute(
        email: email,
        password: password,
      );
      state = AuthAuthenticated(user);
      return true;
    } catch (e) {
      final errorMsg = e.toString().replaceAll('Exception: ', '');
      state = AuthError(errorMsg);
      return false;
    }
  }

  Future<bool> signUp({
    required String name,
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    state = const AuthLoading();
    try {
      await _signUpUseCase.execute(
        name: name,
        email: email,
        password: password,
        confirmPassword: confirmPassword,
      );
      // After signup, state returns to initial/pending verification
      state = const AuthInitial();
      return true;
    } catch (e) {
      final errorMsg = e.toString().replaceAll('Exception: ', '');
      state = AuthError(errorMsg);
      return false;
    }
  }

  Future<bool> verifyEmail({
    required String email,
    required String code,
  }) async {
    state = const AuthLoading();
    try {
      final user = await _verifyEmailUseCase.execute(
        email: email,
        code: code,
      );
      state = AuthAuthenticated(user);
      return true;
    } catch (e) {
      final errorMsg = e.toString().replaceAll('Exception: ', '');
      state = AuthError(errorMsg);
      return false;
    }
  }

  Future<bool> resendVerificationCode({
    required String email,
  }) async {
    try {
      await _resendVerificationCodeUseCase.execute(email: email);
      return true;
    } catch (e) {
      final errorMsg = e.toString().replaceAll('Exception: ', '');
      state = AuthError(errorMsg);
      return false;
    }
  }

  Future<bool> loginWithGoogle() async {
    state = const AuthLoading();
    try {
      final user = await _socialLoginUseCase.executeGoogle();
      state = AuthAuthenticated(user);
      return true;
    } catch (e) {
      final errorMsg = e.toString().replaceAll('Exception: ', '');
      state = AuthError(errorMsg);
      return false;
    }
  }

  void logout() {
    state = const AuthInitial();
  }

  void resetError() {
    if (state is AuthError) {
      state = const AuthInitial();
    }
  }
}
