import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../constants/enums/gender.dart';
import '../../../../core/network/connectivity_service.dart';
import '../../../../core/sync/sync_service.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/complete_profile_usecase.dart';
import '../../domain/usecases/complete_guest_profile_usecase.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/request_password_reset_usecase.dart';
import '../../domain/usecases/resend_verification_code_usecase.dart';
import '../../domain/usecases/reset_password_usecase.dart';
import '../../domain/usecases/save_guest_name_usecase.dart';
import '../../domain/usecases/signup_usecase.dart';
import '../../domain/usecases/social_login_usecase.dart';
import '../../domain/usecases/verify_email_usecase.dart';

abstract class AuthState {
  const AuthState();

  bool get isGuest => this is AuthGuest;
  String? get guestName => this is AuthGuest ? (this as AuthGuest).name : null;
  Gender? get guestGender => this is AuthGuest ? (this as AuthGuest).gender : null;
}

class AuthInitial extends AuthState {
  const AuthInitial();
}

class AuthLoading extends AuthState {
  const AuthLoading();
}

class AuthAuthenticated extends AuthState {
  final UserEntity user;
  final bool isOffline;
  final int pendingSyncCount;
  final bool isSyncing;

  const AuthAuthenticated(
    this.user, {
    this.isOffline = false,
    this.pendingSyncCount = 0,
    this.isSyncing = false,
  });

  AuthAuthenticated copyWith({
    UserEntity? user,
    bool? isOffline,
    int? pendingSyncCount,
    bool? isSyncing,
  }) {
    return AuthAuthenticated(
      user ?? this.user,
      isOffline: isOffline ?? this.isOffline,
      pendingSyncCount: pendingSyncCount ?? this.pendingSyncCount,
      isSyncing: isSyncing ?? this.isSyncing,
    );
  }
}

class AuthGuest extends AuthState {
  final String name;
  final Gender? gender;
  final bool isComplete;

  const AuthGuest({
    required this.name,
    this.gender,
    this.isComplete = false,
  });

  AuthGuest copyWith({
    String? name,
    Gender? gender,
    bool? isComplete,
  }) {
    return AuthGuest(
      name: name ?? this.name,
      gender: gender ?? this.gender,
      isComplete: isComplete ?? this.isComplete,
    );
  }
}

class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}

class AuthError extends AuthState {
  final String message;
  const AuthError(this.message);
}

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthRepository _authRepository;
  final LoginUseCase _loginUseCase;
  final SignUpUseCase _signUpUseCase;
  final SocialLoginUseCase _socialLoginUseCase;
  final VerifyEmailUseCase _verifyEmailUseCase;
  final ResendVerificationCodeUseCase _resendVerificationCodeUseCase;
  final RequestPasswordResetUseCase _requestPasswordResetUseCase;
  final ResetPasswordUseCase _resetPasswordUseCase;
  final CompleteProfileUseCase? _completeProfileUseCase;
  final SaveGuestNameUseCase? _saveGuestNameUseCase;
  final CompleteGuestProfileUseCase? _completeGuestProfileUseCase;
  final ConnectivityService _connectivityService;
  final SyncService _syncService;

  StreamSubscription? _connectivitySub;
  StreamSubscription? _pendingCountSub;
  StreamSubscription? _isSyncingSub;

  AuthNotifier({
    required AuthRepository authRepository,
    required LoginUseCase loginUseCase,
    required SignUpUseCase signUpUseCase,
    required SocialLoginUseCase socialLoginUseCase,
    required VerifyEmailUseCase verifyEmailUseCase,
    required ResendVerificationCodeUseCase resendVerificationCodeUseCase,
    required RequestPasswordResetUseCase requestPasswordResetUseCase,
    required ResetPasswordUseCase resetPasswordUseCase,
    required ConnectivityService connectivityService,
    required SyncService syncService,
    CompleteProfileUseCase? completeProfileUseCase,
    SaveGuestNameUseCase? saveGuestNameUseCase,
    CompleteGuestProfileUseCase? completeGuestProfileUseCase,
  })  : _authRepository = authRepository,
        _loginUseCase = loginUseCase,
        _signUpUseCase = signUpUseCase,
        _socialLoginUseCase = socialLoginUseCase,
        _verifyEmailUseCase = verifyEmailUseCase,
        _resendVerificationCodeUseCase = resendVerificationCodeUseCase,
        _requestPasswordResetUseCase = requestPasswordResetUseCase,
        _resetPasswordUseCase = resetPasswordUseCase,
        _completeProfileUseCase = completeProfileUseCase,
        _saveGuestNameUseCase = saveGuestNameUseCase,
        _completeGuestProfileUseCase = completeGuestProfileUseCase,
        _connectivityService = connectivityService,
        _syncService = syncService,
        super(const AuthInitial()) {
    _listenToEvents();
  }

  void _listenToEvents() {
    _connectivitySub = _connectivityService.onConnectivityChanged.listen((isOnline) {
      if (state is AuthAuthenticated) {
        final current = state as AuthAuthenticated;
        state = current.copyWith(
          isOffline: !isOnline,
          pendingSyncCount: _syncService.pendingCount,
        );
      }
    });

    _pendingCountSub = _syncService.onPendingCountChanged.listen((count) {
      if (state is AuthAuthenticated) {
        final current = state as AuthAuthenticated;
        state = current.copyWith(pendingSyncCount: count);
      }
    });

    _isSyncingSub = _syncService.onIsSyncingChanged.listen((isSyncing) {
      if (state is AuthAuthenticated) {
        final current = state as AuthAuthenticated;
        state = current.copyWith(isSyncing: isSyncing);
      }
    });
  }

  bool get isGuest => state is AuthGuest;
  String? get guestName => state is AuthGuest ? (state as AuthGuest).name : null;
  Gender? get guestGender => state is AuthGuest ? (state as AuthGuest).gender : null;

  Future<bool> checkExistingSession() async {
    state = const AuthLoading();
    try {
      final user = await _authRepository.checkExistingSession();
      if (user != null) {
        state = AuthAuthenticated(
          user,
          isOffline: !_connectivityService.isOnline,
          pendingSyncCount: _syncService.pendingCount,
          isSyncing: _syncService.isSyncing,
        );
        return true;
      }

      // Check for an existing local guest profile
      final guest = _authRepository.getGuestProfile();
      if (guest != null && guest.name.trim().isNotEmpty) {
        state = AuthGuest(
          name: guest.name,
          gender: guest.gender,
          isComplete: guest.isComplete,
        );
        return true;
      }

      state = const AuthUnauthenticated();
      return false;
    } catch (e) {
      state = const AuthUnauthenticated();
      return false;
    }
  }

  Future<bool> startGuestSession({required String name}) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      state = const AuthError('Name is required');
      return false;
    }
    try {
      if (_saveGuestNameUseCase != null) {
        await _saveGuestNameUseCase.execute(name: trimmed);
      } else {
        await _authRepository.saveGuestName(trimmed);
      }
      state = AuthGuest(name: trimmed, isComplete: false);
      return true;
    } catch (e) {
      final errorMsg = e.toString().replaceAll('Exception: ', '');
      state = AuthError(errorMsg);
      return false;
    }
  }

  Future<bool> completeGuestProfile({required Gender gender}) async {
    try {
      if (_completeGuestProfileUseCase != null) {
        await _completeGuestProfileUseCase.execute(gender: gender);
      } else {
        await _authRepository.completeGuestProfile(gender: gender);
      }
      final currentName = state is AuthGuest
          ? (state as AuthGuest).name
          : (_authRepository.getGuestProfile()?.name ?? 'Guest');
      state = AuthGuest(
        name: currentName,
        gender: gender,
        isComplete: true,
      );
      return true;
    } catch (e) {
      final errorMsg = e.toString().replaceAll('Exception: ', '');
      state = AuthError(errorMsg);
      return false;
    }
  }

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
      state = AuthAuthenticated(
        user,
        isOffline: !_connectivityService.isOnline,
        pendingSyncCount: _syncService.pendingCount,
      );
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
    bool isPasswordReset = false,
  }) async {
    state = const AuthLoading();
    try {
      final user = await _verifyEmailUseCase.execute(
        email: email,
        code: code,
        isPasswordReset: isPasswordReset,
      );
      state = AuthAuthenticated(
        user,
        isOffline: !_connectivityService.isOnline,
        pendingSyncCount: _syncService.pendingCount,
      );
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
      state = AuthAuthenticated(
        user,
        isOffline: !_connectivityService.isOnline,
        pendingSyncCount: _syncService.pendingCount,
      );
      return true;
    } catch (e) {
      final errorMsg = e.toString().replaceAll('Exception: ', '');
      state = AuthError(errorMsg);
      return false;
    }
  }

  Future<bool> requestPasswordReset({
    required String email,
  }) async {
    state = const AuthLoading();
    try {
      await _requestPasswordResetUseCase.execute(email: email);
      state = const AuthInitial();
      return true;
    } catch (e) {
      final errorMsg = e.toString().replaceAll('Exception: ', '');
      state = AuthError(errorMsg);
      return false;
    }
  }

  Future<bool> resetPassword({
    required String email,
    required String newPassword,
    required String confirmPassword,
  }) async {
    state = const AuthLoading();
    try {
      await _resetPasswordUseCase.execute(
        email: email,
        newPassword: newPassword,
        confirmPassword: confirmPassword,
      );
      state = const AuthInitial();
      return true;
    } catch (e) {
      final errorMsg = e.toString().replaceAll('Exception: ', '');
      state = AuthError(errorMsg);
      return false;
    }
  }

  Future<bool> completeProfile({
    required Gender gender,
  }) async {
    try {
      final useCase = _completeProfileUseCase;
      final user = useCase != null
          ? await useCase.execute(gender: gender)
          : await _authRepository.completeProfile(gender: gender);
      state = AuthAuthenticated(
        user,
        isOffline: !_connectivityService.isOnline,
        pendingSyncCount: _syncService.pendingCount,
      );
      return true;
    } catch (e) {
      final errorMsg = e.toString().replaceAll('Exception: ', '');
      state = AuthError(errorMsg);
      return false;
    }
  }

  Future<bool> updateProfile({
    String? name,
    Gender? gender,
    DateTime? dateOfBirth,
    String? country,
  }) async {
    if (state is AuthGuest) {
      try {
        final currentGuest = state as AuthGuest;
        final newName = (name != null && name.trim().isNotEmpty) ? name.trim() : currentGuest.name;
        final newGender = gender ?? currentGuest.gender;
        if (name != null && name.trim().isNotEmpty) {
          await _authRepository.saveGuestName(newName);
        }
        if (newGender != null) {
          await _authRepository.completeGuestProfile(gender: newGender);
        }
        state = AuthGuest(
          name: newName,
          gender: newGender,
          isComplete: true,
        );
        return true;
      } catch (e) {
        final errorMsg = e.toString().replaceAll('Exception: ', '');
        state = AuthError(errorMsg);
        return false;
      }
    }

    try {
      final updatedUser = await _authRepository.updateProfile(
        name: name,
        gender: gender,
        dateOfBirth: dateOfBirth,
        country: country,
      );
      state = AuthAuthenticated(
        updatedUser,
        isOffline: !_connectivityService.isOnline,
        pendingSyncCount: _syncService.pendingCount,
        isSyncing: _syncService.isSyncing,
      );
      return true;
    } catch (e) {
      final errorMsg = e.toString().replaceAll('Exception: ', '');
      state = AuthError(errorMsg);
      return false;
    }
  }

  Future<void> triggerManualSync() async {
    await _syncService.processQueue();
    final cached = await _authRepository.getCachedUser();
    if (cached != null && state is AuthAuthenticated) {
      final current = state as AuthAuthenticated;
      state = current.copyWith(
        user: cached,
        pendingSyncCount: _syncService.pendingCount,
      );
    }
  }

  void toggleSimulatedConnectivity(bool online) {
    _connectivityService.setSimulatedConnectivity(online);
  }

  Future<void> logout() async {
    await _authRepository.logout();
    state = const AuthUnauthenticated();
  }

  void resetError() {
    if (state is AuthError) {
      state = const AuthInitial();
    }
  }

  @override
  void dispose() {
    _connectivitySub?.cancel();
    _pendingCountSub?.cancel();
    _isSyncingSub?.cancel();
    super.dispose();
  }
}
