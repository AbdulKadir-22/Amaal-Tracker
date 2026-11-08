import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:amaal_tracker/app/di/providers.dart';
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
import 'package:amaal_tracker/features/auth/presentation/screens/splash_screen.dart';

class WidgetTestTokenStorage extends TokenStorage {
  @override
  Future<bool> hasSession() async => false;
}

class WidgetTestLocalDataSource implements AuthLocalDataSource {
  @override
  Future<void> saveUser(UserModel user) async {}
  @override
  UserModel? getUser() => null;
  @override
  Future<void> deleteUser() async {}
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

class WidgetTestConnectivityService extends ConnectivityService {
  @override
  bool get isOnline => true;
}

class WidgetTestAuthRepository implements AuthRepository {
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
      UserModel(id: '1', name: 'User', email: 'u@g.com', createdAt: DateTime.now());
  @override
  Future<UserEntity> updateProfile({String? name, Gender? gender, DateTime? dateOfBirth, String? country}) async =>
      UserModel(
        id: '1',
        name: name ?? 'User',
        email: 'u@g.com',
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

  testWidgets('App renders splash screen initially', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final sharedPrefs = await SharedPreferences.getInstance();

    final conn = WidgetTestConnectivityService();
    final local = WidgetTestLocalDataSource();
    final token = WidgetTestTokenStorage();
    final api = ApiClient(tokenStorage: token);
    final sync = SyncService(apiClient: api, localDataSource: local, connectivityService: conn);
    final repo = WidgetTestAuthRepository();

    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const SplashScreen(),
        ),
        GoRoute(
          path: '/welcome',
          builder: (context, state) => const SizedBox(),
        ),
        GoRoute(
          path: '/home',
          builder: (context, state) => const SizedBox(),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(sharedPrefs),
          connectivityServiceProvider.overrideWithValue(conn),
          authLocalDataSourceProvider.overrideWithValue(local),
          tokenStorageProvider.overrideWithValue(token),
          syncServiceProvider.overrideWithValue(sync),
          authRepositoryProvider.overrideWithValue(repo),
        ],
        child: MaterialApp.router(
          routerConfig: router,
        ),
      ),
    );

    expect(find.byType(SplashScreen), findsOneWidget);
    await tester.pumpAndSettle();
  });
}
