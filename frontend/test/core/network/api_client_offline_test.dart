import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:amaal_tracker/core/network/api_client.dart';
import 'package:amaal_tracker/core/storage/token_storage.dart';

class InMemoryTokenStorage extends TokenStorage {
  String? _access;
  String? _refresh;

  InMemoryTokenStorage({String? access, String? refresh})
      : _access = access,
        _refresh = refresh;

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

void main() {
  group('ApiClient Offline-First & Refresh Token Resilience Tests', () {
    test('Transient network failure during token refresh maintains session tokens', () async {
      final tokenStorage = InMemoryTokenStorage(
        access: 'expired_access_token',
        refresh: 'valid_refresh_token',
      );

      final client = MockClient((request) async {
        if (request.url.path.endsWith('/auth/refresh')) {
          // Simulate server timeout/503 or network failure
          return http.Response('Service Unavailable', 503);
        }
        // First request returns 401 unauthenticated
        return http.Response(jsonEncode({'message': 'Token expired'}), 401);
      });

      final apiClient = ApiClient(client: client, tokenStorage: tokenStorage);

      // Executing an authenticated call should fail with NetworkException, NOT clear tokens
      expect(
        () => apiClient.get('/user/profile', requireAuth: true),
        throwsA(isA<NetworkException>()),
      );

      // Verify tokens are still intact (user NOT logged out offline!)
      expect(await tokenStorage.hasSession(), isTrue);
      expect(await tokenStorage.getRefreshToken(), equals('valid_refresh_token'));
    });

    test('Definitive 401 rejection on /auth/refresh clears tokens and throws AuthRejectedException', () async {
      final tokenStorage = InMemoryTokenStorage(
        access: 'expired_access_token',
        refresh: 'revoked_refresh_token',
      );

      final client = MockClient((request) async {
        if (request.url.path.endsWith('/auth/refresh')) {
          return http.Response(jsonEncode({'message': 'Invalid refresh token'}), 401);
        }
        return http.Response(jsonEncode({'message': 'Token expired'}), 401);
      });

      final apiClient = ApiClient(client: client, tokenStorage: tokenStorage);

      await expectLater(
        () => apiClient.get('/user/profile', requireAuth: true),
        throwsA(isA<AuthRejectedException>()),
      );

      // Session tokens must now be cleared
      expect(await tokenStorage.hasSession(), isFalse);
    });

    test('Concurrent requests share a single refresh attempt (single-flight)', () async {
      final tokenStorage = InMemoryTokenStorage(
        access: 'expired_access_token',
        refresh: 'valid_refresh_token',
      );

      int refreshCallCount = 0;

      final client = MockClient((request) async {
        if (request.url.path.endsWith('/auth/refresh')) {
          refreshCallCount++;
          await Future.delayed(const Duration(milliseconds: 50));
          return http.Response(
            jsonEncode({
              'data': {
                'access_token': 'new_access_token',
                'refresh_token': 'new_refresh_token',
              }
            }),
            200,
          );
        }

        final authHeader = request.headers['Authorization'];
        if (authHeader == 'Bearer new_access_token') {
          return http.Response(jsonEncode({'data': {'status': 'ok'}}), 200);
        }

        return http.Response(jsonEncode({'message': 'Unauthorized'}), 401);
      });

      final apiClient = ApiClient(client: client, tokenStorage: tokenStorage);

      // Fire 3 concurrent requests simultaneously
      final results = await Future.wait([
        apiClient.get('/user/profile', requireAuth: true),
        apiClient.get('/user/profile', requireAuth: true),
        apiClient.get('/user/profile', requireAuth: true),
      ]);

      expect(results.length, equals(3));
      // Refresh must only have been invoked exactly once!
      expect(refreshCallCount, equals(1));
      expect(await tokenStorage.getAccessToken(), equals('new_access_token'));
    });
  });
}
