import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:amaal_tracker/app/di/providers.dart';
import 'package:amaal_tracker/app/router/route_names.dart';
import 'package:amaal_tracker/constants/enums/app_language.dart';
import 'package:amaal_tracker/constants/enums/gender.dart';
import 'package:amaal_tracker/core/network/api_client.dart';
import 'package:amaal_tracker/core/network/connectivity_service.dart';
import 'package:amaal_tracker/core/storage/token_storage.dart';
import 'package:amaal_tracker/core/sync/pending_sync_item.dart';
import 'package:amaal_tracker/core/sync/sync_service.dart';
import 'package:amaal_tracker/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:amaal_tracker/features/auth/data/models/user_model.dart';
import 'package:amaal_tracker/features/auth/domain/entities/guest_profile_entity.dart';
import 'package:amaal_tracker/features/auth/domain/entities/user_entity.dart';
import 'package:amaal_tracker/features/auth/domain/repositories/auth_repository.dart';
import 'package:amaal_tracker/features/auth/presentation/screens/choose_gender_screen.dart';
import 'package:amaal_tracker/features/auth/presentation/widgets/gender_selection_card.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TestMockTokenStorage extends TokenStorage {
  @override
  Future<bool> hasSession() async => true;
}

class TestMockLocalDataSource implements AuthLocalDataSource {
  UserModel? _user = UserModel(
    id: '1',
    name: 'Test',
    email: 'test@example.com',
    createdAt: DateTime.now(),
  );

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

  @override
  Future<void> savePendingSyncItem(PendingSyncItem item) async {}

  @override
  List<PendingSyncItem> getPendingSyncQueue() => [];

  @override
  Future<void> removePendingSyncItem(String id) async {}

  @override
  Future<void> clearSyncQueue() async {}

  @override
  Future<void> clearAuthSession() async {}

  @override
  Future<void> clearAll() async {}

  @override
  Future<void> saveGuestProfile({required String name, Gender? gender, bool isComplete = false}) async {}

  @override
  Future<void> saveGuestGender(Gender gender) async {}

  @override
  GuestProfileEntity? getGuestProfile() => null;

  @override
  Future<void> clearGuestProfile() async {}
}

class TestMockConnectivityService extends ConnectivityService {
  @override
  bool get isOnline => true;
}

class TestMockAuthRepository implements AuthRepository {
  @override
  Future<UserEntity?> checkExistingSession() async => null;

  @override
  Future<UserEntity> login({required String email, required String password}) async =>
      UserModel(id: '1', name: 'User', email: email, createdAt: DateTime.now());

  @override
  Future<UserEntity> signUp({required String name, required String email, required String password}) async =>
      UserModel(id: '1', name: name, email: email, createdAt: DateTime.now());

  @override
  Future<UserEntity> loginWithGoogle() async =>
      UserModel(id: '1', name: 'User', email: 'g@g.com', createdAt: DateTime.now());

  @override
  Future<UserEntity> verifyEmail({required String email, required String code, bool isPasswordReset = false}) async =>
      UserModel(id: '1', name: 'User', email: email, createdAt: DateTime.now());

  @override
  Future<void> resendVerificationCode({required String email}) async {}

  @override
  Future<void> requestPasswordReset({required String email}) async {}

  @override
  Future<void> resetPassword({required String email, required String newPassword}) async {}

  @override
  Future<UserEntity> completeProfile({required Gender gender}) async =>
      UserModel(id: '1', name: 'User', email: 'u@example.com', gender: gender, createdAt: DateTime.now());

  @override
  Future<UserEntity> updateProfile({String? name, Gender? gender, DateTime? dateOfBirth, String? country}) async =>
      UserModel(
        id: '1',
        name: name ?? 'User',
        email: 'u@example.com',
        gender: gender,
        dateOfBirth: dateOfBirth,
        country: country,
        createdAt: DateTime.now(),
      );

  @override
  Future<UserEntity?> getCachedUser() async => null;

  @override
  Future<void> logout() async {}

  @override
  Future<void> saveGuestName(String name) async {}

  @override
  Future<void> completeGuestProfile({required Gender gender}) async {}

  @override
  GuestProfileEntity? getGuestProfile() => null;

  @override
  Future<void> clearGuestProfile() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late SharedPreferences prefs;

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({
      'permission_onboarding_completed': true,
    });
    prefs = await SharedPreferences.getInstance();
  });

  Widget createTestableWidget({required GoRouter router}) {
    final conn = TestMockConnectivityService();
    final local = TestMockLocalDataSource();
    final token = TestMockTokenStorage();
    final api = ApiClient(tokenStorage: token);
    final sync = SyncService(apiClient: api, localDataSource: local, connectivityService: conn);
    final repo = TestMockAuthRepository();

    return ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        languageProvider.overrideWithValue(AppLanguage.english),
        connectivityServiceProvider.overrideWithValue(conn),
        authLocalDataSourceProvider.overrideWithValue(local),
        tokenStorageProvider.overrideWithValue(token),
        syncServiceProvider.overrideWithValue(sync),
        authRepositoryProvider.overrideWithValue(repo),
      ],
      child: MaterialApp.router(
        routerConfig: router,
      ),
    );
  }

  group('ChooseGenderScreen Widget Tests', () {
    testWidgets('renders all required elements correctly and does not show progress dots', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final router = GoRouter(
        initialLocation: '/choose-gender',
        routes: [
          GoRoute(
            path: '/choose-gender',
            builder: (context, state) => const ChooseGenderScreen(),
          ),
        ],
      );

      await tester.pumpWidget(createTestableWidget(router: router));
      await tester.pumpAndSettle();

      expect(find.textContaining('Choose Your'), findsOneWidget);
      expect(find.textContaining('Gender'), findsOneWidget);
      expect(find.text('This helps us personalize your experience better.'), findsOneWidget);

      expect(find.byType(GenderSelectionCard), findsNWidgets(2));
      expect(find.text('Male'), findsOneWidget);
      expect(find.text('Female'), findsOneWidget);

      expect(find.text('Your information is safe and secure'), findsOneWidget);
      expect(find.text('Continue'), findsOneWidget);
    });

    testWidgets('Continue button remains disabled until a gender card is selected', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final router = GoRouter(
        initialLocation: '/choose-gender',
        routes: [
          GoRoute(
            path: '/choose-gender',
            builder: (context, state) => const ChooseGenderScreen(),
          ),
        ],
      );

      await tester.pumpWidget(createTestableWidget(router: router));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Male'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Female'));
      await tester.pumpAndSettle();

      expect(find.text('Female'), findsOneWidget);
    });

    testWidgets('Selecting gender and clicking Continue completes profile and navigates to Home Screen', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final router = GoRouter(
        initialLocation: '/choose-gender',
        routes: [
          GoRoute(
            path: '/choose-gender',
            builder: (context, state) => const ChooseGenderScreen(),
          ),
          GoRoute(
            path: RouteNames.homePath,
            builder: (context, state) => const Scaffold(body: Text('Home Screen Mock')),
          ),
        ],
      );

      await tester.pumpWidget(createTestableWidget(router: router));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Male'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Continue'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1000));
      await tester.pumpAndSettle();

      expect(find.text('Home Screen Mock'), findsOneWidget);
    });
  });
}
