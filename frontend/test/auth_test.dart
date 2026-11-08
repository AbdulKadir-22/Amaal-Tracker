import 'package:flutter_test/flutter_test.dart';
import 'package:amaal_tracker/constants/enums/gender.dart';
import 'package:amaal_tracker/core/network/api_client.dart';
import 'package:amaal_tracker/core/network/connectivity_service.dart';
import 'package:amaal_tracker/core/storage/token_storage.dart';
import 'package:amaal_tracker/core/sync/pending_sync_item.dart';
import 'package:amaal_tracker/core/sync/sync_service.dart';
import 'package:amaal_tracker/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:amaal_tracker/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:amaal_tracker/features/auth/data/models/user_model.dart';
import 'package:amaal_tracker/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:amaal_tracker/features/auth/domain/entities/guest_profile_entity.dart';
import 'package:amaal_tracker/features/auth/domain/usecases/login_usecase.dart';
import 'package:amaal_tracker/features/auth/domain/usecases/request_password_reset_usecase.dart';
import 'package:amaal_tracker/features/auth/domain/usecases/reset_password_usecase.dart';
import 'package:amaal_tracker/features/auth/domain/usecases/signup_usecase.dart';
import 'package:amaal_tracker/features/auth/domain/usecases/social_login_usecase.dart';
import 'package:amaal_tracker/features/auth/domain/usecases/verify_email_usecase.dart';
import 'package:amaal_tracker/features/auth/domain/usecases/resend_verification_code_usecase.dart';
import 'package:amaal_tracker/features/auth/domain/usecases/complete_profile_usecase.dart';
import 'package:amaal_tracker/features/auth/presentation/providers/auth_state_provider.dart';

class MockTokenStorage extends TokenStorage {
  String? _access;
  String? _refresh;

  @override
  Future<void> saveTokens({required String accessToken, required String refreshToken}) async {
    _access = accessToken;
    _refresh = refreshToken;
  }

  @override
  Future<String?> getAccessToken() async => _access;

  @override
  Future<String?> getRefreshToken() async => _refresh;

  @override
  Future<bool> hasSession() async => _access != null || _refresh != null;

  @override
  Future<void> clearTokens() async {
    _access = null;
    _refresh = null;
  }
}

class MockAuthLocalDataSource implements AuthLocalDataSource {
  UserModel? _user;
  final List<PendingSyncItem> _queue = [];

  @override
  Future<void> saveUser(UserModel user) async {
    _user = user;
  }

  @override
  UserModel? getUser() => _user;

  @override
  Future<void> deleteUser() async {
    _user = null;
  }

  GuestProfileEntity? _guestProfile;

  @override
  Future<void> saveGuestProfile({
    required String name,
    Gender? gender,
    bool isComplete = false,
  }) async {
    _guestProfile = GuestProfileEntity(
      name: name,
      gender: gender,
      isComplete: isComplete,
    );
  }

  @override
  Future<void> saveGuestGender(Gender gender) async {
    if (_guestProfile != null) {
      _guestProfile = _guestProfile!.copyWith(gender: gender, isComplete: true);
    }
  }

  @override
  GuestProfileEntity? getGuestProfile() => _guestProfile;

  @override
  Future<void> clearGuestProfile() async {
    _guestProfile = null;
  }

  @override
  Future<void> savePendingSyncItem(PendingSyncItem item) async {
    _queue.add(item);
  }

  @override
  List<PendingSyncItem> getPendingSyncQueue() => _queue;

  @override
  Future<void> removePendingSyncItem(String id) async {
    _queue.removeWhere((item) => item.id == id);
  }

  @override
  Future<void> clearSyncQueue() async {
    _queue.clear();
  }

  @override
  Future<void> clearAuthSession() async {
    _user = null;
    _queue.clear();
  }

  @override
  Future<void> clearAll() async {
    _user = null;
    _guestProfile = null;
    _queue.clear();
  }
}

class MockConnectivityService extends ConnectivityService {
  @override
  bool get isOnline => true;
}

class MockAuthRemoteDataSource implements AuthRemoteDataSource {
  @override
  Future<UserModel> login({required String email, required String password}) async {
    if (email == 'error@test.com') {
      throw Exception('Invalid credentials');
    }
    return UserModel(
      id: 'usr_test',
      name: 'Test User',
      email: email,
      gender: Gender.male,
      isVerified: true,
      createdAt: DateTime.now(),
    );
  }

  @override
  Future<UserModel> signUp({required String name, required String email, required String password}) async {
    return UserModel(
      id: 'usr_new',
      name: name,
      email: email,
      isVerified: false,
      createdAt: DateTime.now(),
    );
  }

  @override
  Future<UserModel> loginWithGoogle() async {
    return UserModel(
      id: 'usr_google',
      name: 'Google User',
      email: 'google@test.com',
      isVerified: true,
      createdAt: DateTime.now(),
    );
  }

  @override
  Future<UserModel> verifyEmail({required String email, required String code, bool isPasswordReset = false}) async {
    if (code == '000000') {
      throw Exception('Invalid code');
    }
    return UserModel(
      id: 'usr_verified',
      name: 'Verified User',
      email: email,
      isVerified: true,
      createdAt: DateTime.now(),
    );
  }

  @override
  Future<void> resendVerificationCode({required String email}) async {}

  @override
  Future<void> requestPasswordReset({required String email}) async {}

  @override
  Future<void> resetPassword({required String email, required String newPassword}) async {}

  @override
  Future<UserModel> completeProfile({required String gender}) async {
    return UserModel(
      id: 'usr_completed',
      name: 'Completed User',
      email: 'completed@test.com',
      gender: Gender.values.firstWhere((g) => g.value == gender, orElse: () => Gender.male),
      isVerified: true,
      createdAt: DateTime.now(),
    );
  }
}

class MockSyncService extends SyncService {
  MockSyncService({
    required super.apiClient,
    required super.localDataSource,
    required super.connectivityService,
  });

  @override
  int get pendingCount => 0;

  @override
  Future<void> processQueue() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Auth Clean Architecture & Offline-First State Tests', () {
    late MockAuthRemoteDataSource remoteDataSource;
    late MockAuthLocalDataSource localDataSource;
    late MockTokenStorage tokenStorage;
    late MockConnectivityService connectivityService;
    late ApiClient apiClient;
    late MockSyncService syncService;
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
      remoteDataSource = MockAuthRemoteDataSource();
      localDataSource = MockAuthLocalDataSource();
      tokenStorage = MockTokenStorage();
      connectivityService = MockConnectivityService();
      apiClient = ApiClient(tokenStorage: tokenStorage);
      syncService = MockSyncService(
        apiClient: apiClient,
        localDataSource: localDataSource,
        connectivityService: connectivityService,
      );

      repository = AuthRepositoryImpl(
        remoteDataSource: remoteDataSource,
        localDataSource: localDataSource,
        tokenStorage: tokenStorage,
        connectivityService: connectivityService,
        syncService: syncService,
      );

      loginUseCase = LoginUseCase(repository);
      signUpUseCase = SignUpUseCase(repository);
      socialLoginUseCase = SocialLoginUseCase(repository);
      verifyEmailUseCase = VerifyEmailUseCase(repository);
      resendVerificationCodeUseCase = ResendVerificationCodeUseCase(repository);
      requestPasswordResetUseCase = RequestPasswordResetUseCase(repository);
      resetPasswordUseCase = ResetPasswordUseCase(repository);
      completeProfileUseCase = CompleteProfileUseCase(repository);

      authNotifier = AuthNotifier(
        authRepository: repository,
        loginUseCase: loginUseCase,
        signUpUseCase: signUpUseCase,
        socialLoginUseCase: socialLoginUseCase,
        verifyEmailUseCase: verifyEmailUseCase,
        resendVerificationCodeUseCase: resendVerificationCodeUseCase,
        requestPasswordResetUseCase: requestPasswordResetUseCase,
        resetPasswordUseCase: resetPasswordUseCase,
        completeProfileUseCase: completeProfileUseCase,
        connectivityService: connectivityService,
        syncService: syncService,
      );
    });

    test('Initial state is AuthInitial', () {
      expect(authNotifier.state, isA<AuthInitial>());
    });

    test('Successful Login saves session & transitions to AuthAuthenticated', () async {
      final success = await authNotifier.login(
        email: 'user@test.com',
        password: 'password123',
      );

      expect(success, isTrue);
      expect(authNotifier.state, isA<AuthAuthenticated>());
      final authUser = (authNotifier.state as AuthAuthenticated).user;
      expect(authUser.email, equals('user@test.com'));
      expect(localDataSource.getUser(), isNotNull);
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

    test('Successful completeProfile transitions to AuthAuthenticated', () async {
      final success = await authNotifier.completeProfile(gender: Gender.male);

      expect(success, isTrue);
      expect(authNotifier.state, isA<AuthAuthenticated>());
    });

    test('Logout clears local session and token storage', () async {
      await tokenStorage.saveTokens(accessToken: 'abc', refreshToken: 'xyz');
      await authNotifier.login(email: 'user@test.com', password: 'password123');

      await authNotifier.logout();

      expect(authNotifier.state, isA<AuthUnauthenticated>());
      expect(await tokenStorage.hasSession(), isFalse);
      expect(localDataSource.getUser(), isNull);
    });

    test('Startup with cached session and backend unreachable maintains session', () async {
      await tokenStorage.saveTokens(accessToken: 'cached_access', refreshToken: 'cached_refresh');
      await localDataSource.saveUser(
        UserModel(
          id: 'usr_offline',
          name: 'Offline User',
          email: 'offline@amaal.app',
          gender: Gender.male,
          isVerified: true,
          createdAt: DateTime.now(),
        ),
      );

      final hasSession = await authNotifier.checkExistingSession();
      expect(hasSession, isTrue);
      expect(authNotifier.state, isA<AuthAuthenticated>());
      final authState = authNotifier.state as AuthAuthenticated;
      expect(authState.user.email, equals('offline@amaal.app'));
      expect(await tokenStorage.hasSession(), isTrue);
    });

    test('Logout then Guest does not leak previous user profile/email', () async {
      await tokenStorage.saveTokens(accessToken: 'usr_token', refreshToken: 'usr_refresh');
      await authNotifier.login(email: 'logged_in@user.com', password: 'password123');
      expect(authNotifier.state, isA<AuthAuthenticated>());

      await authNotifier.logout();
      expect(authNotifier.state, isA<AuthUnauthenticated>());
      expect(localDataSource.getUser(), isNull);

      final guestStarted = await authNotifier.startGuestSession(name: 'Guest Traveler');
      expect(guestStarted, isTrue);
      expect(authNotifier.state, isA<AuthGuest>());
      final guestState = authNotifier.state as AuthGuest;
      expect(guestState.name, equals('Guest Traveler'));
      expect(authNotifier.state.guestName, equals('Guest Traveler'));
      expect(localDataSource.getUser(), isNull);
    });

    test('Login as a different user cleanly overwrites cached profile without field mixing', () async {
      await localDataSource.saveUser(
        UserModel(
          id: 'usr_1',
          name: 'User One',
          email: 'user1@test.com',
          gender: Gender.male,
          country: 'Canada',
          isVerified: true,
          createdAt: DateTime.now(),
        ),
      );

      final loggedIn = await authNotifier.login(email: 'user2@test.com', password: 'password123');
      expect(loggedIn, isTrue);
      expect(authNotifier.state, isA<AuthAuthenticated>());
      final currentUser = (authNotifier.state as AuthAuthenticated).user;
      expect(currentUser.email, equals('user2@test.com'));
      expect(currentUser.name, equals('Test User'));
      final cachedUser = localDataSource.getUser();
      expect(cachedUser?.email, equals('user2@test.com'));
      expect(cachedUser?.country, isNull);
    });
  });
}
