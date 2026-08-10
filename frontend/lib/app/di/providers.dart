import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../constants/enums/app_language.dart';
import '../../core/storage/preference_service.dart';
import '../../features/auth/data/datasources/auth_remote_datasource.dart';
import '../../features/auth/data/datasources/api_auth_remote_datasource.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/login_usecase.dart';
import '../../features/auth/domain/usecases/signup_usecase.dart';
import '../../features/auth/domain/usecases/social_login_usecase.dart';
import '../../features/auth/domain/usecases/verify_email_usecase.dart';
import '../../features/auth/domain/usecases/resend_verification_code_usecase.dart';
import '../../features/auth/domain/usecases/request_password_reset_usecase.dart';
import '../../features/auth/domain/usecases/reset_password_usecase.dart';
import '../../features/auth/domain/usecases/complete_profile_usecase.dart';
import '../../features/auth/presentation/providers/auth_state_provider.dart';

/// SharedPreferences instance provider (overridden in main.dart)
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('sharedPreferencesProvider must be overridden in main.dart');
});

/// Preference Service Provider
final preferenceServiceProvider = Provider<PreferenceService>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return PreferenceService(prefs);
});

/// Language Notifier for persisting language preference changes
class LanguageNotifier extends StateNotifier<AppLanguage> {
  final PreferenceService _preferenceService;

  LanguageNotifier(this._preferenceService)
      : super(_preferenceService.getLanguage());

  Future<void> setLanguage(AppLanguage language) async {
    state = language;
    await _preferenceService.setLanguage(language);
  }
}

final languageNotifierProvider =
    StateNotifierProvider<LanguageNotifier, AppLanguage>((ref) {
  final prefService = ref.watch(preferenceServiceProvider);
  return LanguageNotifier(prefService);
});

/// Alias languageProvider to languageNotifierProvider for backwards compatibility
final languageProvider = Provider<AppLanguage>((ref) {
  return ref.watch(languageNotifierProvider);
});

/// Data Sources
final authRemoteDataSourceProvider = Provider<AuthRemoteDataSource>((ref) {
  return ApiAuthRemoteDataSource();
});

/// Repository
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final remoteDataSource = ref.watch(authRemoteDataSourceProvider);
  return AuthRepositoryImpl(remoteDataSource: remoteDataSource);
});

/// Use Cases
final loginUseCaseProvider = Provider<LoginUseCase>((ref) {
  final repo = ref.watch(authRepositoryProvider);
  return LoginUseCase(repo);
});

final signUpUseCaseProvider = Provider<SignUpUseCase>((ref) {
  final repo = ref.watch(authRepositoryProvider);
  return SignUpUseCase(repo);
});

final socialLoginUseCaseProvider = Provider<SocialLoginUseCase>((ref) {
  final repo = ref.watch(authRepositoryProvider);
  return SocialLoginUseCase(repo);
});

final verifyEmailUseCaseProvider = Provider<VerifyEmailUseCase>((ref) {
  final repo = ref.watch(authRepositoryProvider);
  return VerifyEmailUseCase(repo);
});

final resendVerificationCodeUseCaseProvider = Provider<ResendVerificationCodeUseCase>((ref) {
  final repo = ref.watch(authRepositoryProvider);
  return ResendVerificationCodeUseCase(repo);
});

final requestPasswordResetUseCaseProvider = Provider<RequestPasswordResetUseCase>((ref) {
  final repo = ref.watch(authRepositoryProvider);
  return RequestPasswordResetUseCase(repo);
});

final resetPasswordUseCaseProvider = Provider<ResetPasswordUseCase>((ref) {
  final repo = ref.watch(authRepositoryProvider);
  return ResetPasswordUseCase(repo);
});

final completeProfileUseCaseProvider = Provider<CompleteProfileUseCase>((ref) {
  final repo = ref.watch(authRepositoryProvider);
  return CompleteProfileUseCase(repo);
});

/// Auth State Notifier Provider
final authStateNotifierProvider =
    StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(
    loginUseCase: ref.watch(loginUseCaseProvider),
    signUpUseCase: ref.watch(signUpUseCaseProvider),
    socialLoginUseCase: ref.watch(socialLoginUseCaseProvider),
    verifyEmailUseCase: ref.watch(verifyEmailUseCaseProvider),
    resendVerificationCodeUseCase: ref.watch(resendVerificationCodeUseCaseProvider),
    requestPasswordResetUseCase: ref.watch(requestPasswordResetUseCaseProvider),
    resetPasswordUseCase: ref.watch(resetPasswordUseCaseProvider),
    completeProfileUseCase: ref.watch(completeProfileUseCaseProvider),
  );
});

