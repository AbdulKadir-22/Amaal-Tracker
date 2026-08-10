import 'dart:async';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/storage/token_storage.dart';
import '../models/user_model.dart';
import 'auth_remote_datasource.dart';

class ApiAuthRemoteDataSource implements AuthRemoteDataSource {
  final ApiClient _apiClient;
  final TokenStorage _tokenStorage;

  ApiAuthRemoteDataSource({
    ApiClient? apiClient,
    TokenStorage? tokenStorage,
  })  : _apiClient = apiClient ?? ApiClient(),
        _tokenStorage = tokenStorage ?? TokenStorage();

  @override
  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    final response = await _apiClient.post(
      '/auth/login',
      body: {
        'email': email.trim(),
        'password': password,
      },
    );

    if (response is Map<String, dynamic>) {
      final accessToken = response['access_token'] as String?;
      final refreshToken = response['refresh_token'] as String?;
      if (accessToken != null && refreshToken != null) {
        await _tokenStorage.saveTokens(
          accessToken: accessToken,
          refreshToken: refreshToken,
        );
      }
    }

    return await getUserProfile();
  }

  @override
  Future<UserModel> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final response = await _apiClient.post(
      '/auth/register',
      body: {
        'name': name.trim(),
        'email': email.trim(),
        'password': password,
      },
    );

    if (response is Map<String, dynamic> && response['user'] != null) {
      return UserModel.fromJson(response['user'] as Map<String, dynamic>);
    }

    return UserModel(
      id: '',
      name: name.trim(),
      email: email.trim(),
      isVerified: false,
      createdAt: DateTime.now(),
    );
  }

  @override
  Future<UserModel> loginWithGoogle() async {
    try {
      final redirectUrl = dotenv.env['SUPABASE_REDIRECT_URL'] ?? 'amaaltracker://login-callback';
      
      var session = Supabase.instance.client.auth.currentSession;

      if (session == null) {
        final launched = await Supabase.instance.client.auth.signInWithOAuth(
          OAuthProvider.google,
          redirectTo: redirectUrl,
        );

        if (!launched) {
          throw ApiException('Failed to launch Google Sign-In browser window.');
        }

        final completer = Completer<Session?>();
        final subscription = Supabase.instance.client.auth.onAuthStateChange.listen((data) {
          if (data.session != null && !completer.isCompleted) {
            completer.complete(data.session);
          }
        });

        try {
          session = await completer.future.timeout(
            const Duration(seconds: 30),
            onTimeout: () => null,
          );
        } finally {
          await subscription.cancel();
        }
      }

      final supabaseAccessToken = session?.accessToken;

      if (supabaseAccessToken == null || supabaseAccessToken.isEmpty) {
        throw ApiException('Google authentication cancelled or session expired. Please try again.');
      }

      final response = await _apiClient.post(
        '/auth/oauth',
        body: {
          'supabase_access_token': supabaseAccessToken,
        },
      );

      if (response is Map<String, dynamic>) {
        final accessToken = response['access_token'] as String?;
        final refreshToken = response['refresh_token'] as String?;
        if (accessToken != null && refreshToken != null) {
          await _tokenStorage.saveTokens(
            accessToken: accessToken,
            refreshToken: refreshToken,
          );
        }
      }

      return await getUserProfile();
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Google authentication failed: ${e.toString()}');
    }
  }

  @override
  Future<UserModel> verifyEmail({
    required String email,
    required String code,
    bool isPasswordReset = false,
  }) async {
    final purpose = isPasswordReset ? 'password_reset' : 'verify_email';

    final response = await _apiClient.post(
      '/auth/verify-otp',
      body: {
        'email': email.trim(),
        'otp': code.trim(),
        'code': code.trim(),
        'purpose': purpose,
      },
    );

    if (response is Map<String, dynamic>) {
      if (response['reset_token'] != null) {
        await _tokenStorage.saveResetToken(response['reset_token'] as String);
      }
      if (response['tokens'] != null && response['tokens'] is Map<String, dynamic>) {
        final tokens = response['tokens'] as Map<String, dynamic>;
        final accessToken = tokens['access_token'] as String?;
        final refreshToken = tokens['refresh_token'] as String?;
        if (accessToken != null && refreshToken != null) {
          await _tokenStorage.saveTokens(
            accessToken: accessToken,
            refreshToken: refreshToken,
          );
        }
      }
    }

    if (isPasswordReset) {
      return UserModel(
        id: '',
        name: email.split('@').first,
        email: email.trim(),
        isVerified: true,
        createdAt: DateTime.now(),
      );
    }

    // Fetch user profile using the newly saved session token
    try {
      return await getUserProfile();
    } catch (_) {
      return UserModel(
        id: '',
        name: email.split('@').first,
        email: email.trim(),
        isVerified: true,
        createdAt: DateTime.now(),
      );
    }
  }

  @override
  Future<void> resendVerificationCode({
    required String email,
  }) async {
    await _apiClient.post(
      '/auth/send-otp',
      body: {
        'email': email.trim(),
        'purpose': 'verify_email',
      },
    );
  }

  @override
  Future<void> requestPasswordReset({
    required String email,
  }) async {
    await _apiClient.post(
      '/auth/forgot-password',
      body: {
        'email': email.trim(),
      },
    );
  }

  @override
  Future<void> resetPassword({
    required String email,
    required String newPassword,
  }) async {
    final resetToken = await _tokenStorage.getResetToken();

    if (resetToken == null || resetToken.trim().isEmpty) {
      throw ApiException(
        'Password reset session expired or missing verification code. Please request a new password reset code.',
      );
    }

    await _apiClient.post(
      '/auth/reset-password',
      body: {
        'email': email.trim(),
        'reset_token': resetToken.trim(),
        'new_password': newPassword,
      },
    );

    // Clear reset token after successful password reset
    await _tokenStorage.saveResetToken('');
  }

  @override
  Future<UserModel> completeProfile({
    required String gender,
  }) async {
    final response = await _apiClient.patch(
      '/user/profile',
      requireAuth: true,
      body: {
        'gender': gender,
      },
    );

    if (response is Map<String, dynamic>) {
      return UserModel.fromJson(response);
    }
    return await getUserProfile();
  }

  Future<UserModel> getUserProfile() async {
    final response = await _apiClient.get(
      '/user/profile',
      requireAuth: true,
    );

    if (response is Map<String, dynamic>) {
      return UserModel.fromJson(response);
    }
    throw ApiException('Failed to fetch user profile details');
  }
}
