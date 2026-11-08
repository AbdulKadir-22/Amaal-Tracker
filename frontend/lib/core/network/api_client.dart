import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import '../storage/token_storage.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final dynamic data;

  ApiException(this.message, {this.statusCode, this.data});

  @override
  String toString() => message;
}

class NetworkException extends ApiException {
  NetworkException([super.message = 'Network failure. Please check your internet connection.']);
}

class UnauthenticatedException extends ApiException {
  UnauthenticatedException([super.message = 'Session expired. Please log in again.'])
      : super(statusCode: 401);
}

/// Thrown only when the backend definitively rejects credentials (e.g. invalid/expired/revoked refresh token).
class AuthRejectedException extends ApiException {
  AuthRejectedException([super.message = 'Invalid or expired credentials. Please log in again.'])
      : super(statusCode: 401);
}

enum RefreshResult {
  success,
  networkFailure,
  rejected,
}

class ApiClient {
  final http.Client _client;
  final TokenStorage _tokenStorage;
  Completer<RefreshResult>? _refreshCompleter;

  ApiClient({http.Client? client, TokenStorage? tokenStorage})
      : _client = client ?? http.Client(),
        _tokenStorage = tokenStorage ?? TokenStorage();

  String get baseUrl {
    String? url;
    try {
      url = dotenv.env['API_BASE_URL'];
    } catch (_) {
      url = null;
    }
    if (url == null || url.isEmpty) {
      return 'http://10.0.2.2:8000/api/v1';
    }
    return url.endsWith('/') ? url.substring(0, url.length - 1) : url;
  }

  Future<Map<String, String>> _getHeaders({bool requireAuth = false}) async {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (requireAuth) {
      final token = await _tokenStorage.getAccessToken();
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    }
    return headers;
  }

  Future<dynamic> get(String endpoint, {bool requireAuth = true}) async {
    return _sendWithRetry(() async {
      final uri = Uri.parse('$baseUrl$endpoint');
      final headers = await _getHeaders(requireAuth: requireAuth);
      final response = await _client.get(uri, headers: headers);
      return _handleResponse(response, requireAuth: requireAuth);
    }, endpoint: endpoint, requireAuth: requireAuth);
  }

  Future<dynamic> post(
    String endpoint, {
    Map<String, dynamic>? body,
    bool requireAuth = false,
  }) async {
    return _sendWithRetry(() async {
      final uri = Uri.parse('$baseUrl$endpoint');
      final headers = await _getHeaders(requireAuth: requireAuth);
      final response = await _client.post(
        uri,
        headers: headers,
        body: body != null ? jsonEncode(body) : null,
      );
      return _handleResponse(response, requireAuth: requireAuth);
    }, endpoint: endpoint, requireAuth: requireAuth);
  }

  Future<dynamic> patch(
    String endpoint, {
    Map<String, dynamic>? body,
    bool requireAuth = true,
  }) async {
    return _sendWithRetry(() async {
      final uri = Uri.parse('$baseUrl$endpoint');
      final headers = await _getHeaders(requireAuth: requireAuth);
      final response = await _client.patch(
        uri,
        headers: headers,
        body: body != null ? jsonEncode(body) : null,
      );
      return _handleResponse(response, requireAuth: requireAuth);
    }, endpoint: endpoint, requireAuth: requireAuth);
  }

  Future<dynamic> put(
    String endpoint, {
    Map<String, dynamic>? body,
    bool requireAuth = true,
  }) async {
    return _sendWithRetry(() async {
      final uri = Uri.parse('$baseUrl$endpoint');
      final headers = await _getHeaders(requireAuth: requireAuth);
      final response = await _client.put(
        uri,
        headers: headers,
        body: body != null ? jsonEncode(body) : null,
      );
      return _handleResponse(response, requireAuth: requireAuth);
    }, endpoint: endpoint, requireAuth: requireAuth);
  }

  Future<dynamic> delete(
    String endpoint, {
    bool requireAuth = true,
  }) async {
    return _sendWithRetry(() async {
      final uri = Uri.parse('$baseUrl$endpoint');
      final headers = await _getHeaders(requireAuth: requireAuth);
      final response = await _client.delete(uri, headers: headers);
      return _handleResponse(response, requireAuth: requireAuth);
    }, endpoint: endpoint, requireAuth: requireAuth);
  }

  Future<dynamic> _sendWithRetry(
    Future<dynamic> Function() requestFn, {
    required String endpoint,
    required bool requireAuth,
    Duration timeout = const Duration(seconds: 12),
  }) async {
    try {
      return await requestFn().timeout(
        timeout,
        onTimeout: () {
          throw NetworkException(
            'Connection timed out. Server at $baseUrl is taking too long to respond.',
          );
        },
      );
    } on SocketException {
      throw NetworkException(
        'Unable to connect to server at $baseUrl. Please verify backend server status.',
      );
    } on TimeoutException {
      throw NetworkException(
        'Connection timed out. Server at $baseUrl is taking too long to respond.',
      );
    } on UnauthenticatedException {
      // Avoid infinite loop if endpoint is the refresh endpoint itself
      if (endpoint == '/auth/refresh' || !requireAuth) {
        rethrow;
      }

      // Attempt single-flight automatic token refresh
      final refreshResult = await attemptTokenRefreshResult();
      if (refreshResult == RefreshResult.success) {
        // Retry original request with new access token
        try {
          return await requestFn().timeout(
            timeout,
            onTimeout: () {
              throw NetworkException('Connection timed out after token refresh.');
            },
          );
        } on SocketException {
          throw NetworkException('Network failure after token refresh.');
        } on TimeoutException {
          throw NetworkException('Connection timed out after token refresh.');
        }
      } else if (refreshResult == RefreshResult.rejected) {
        // Only definitive rejection (401/403 on refresh) clears tokens
        await _tokenStorage.clearTokens();
        throw AuthRejectedException(
          'Failed to refresh access session. Please log in again.',
        );
      } else {
        // Network or transient server error while refreshing -> Keep session intact!
        throw NetworkException(
          'Unable to reach authentication server to refresh session. Offline mode maintained.',
        );
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Unexpected error occurred: ${e.toString()}');
    }
  }

  Future<bool> attemptTokenRefresh() async {
    final result = await attemptTokenRefreshResult();
    return result == RefreshResult.success;
  }

  Future<RefreshResult> attemptTokenRefreshResult() async {
    // Single-flight coalescing: concurrent refresh requests share the same operation
    if (_refreshCompleter != null) {
      return _refreshCompleter!.future;
    }

    final completer = Completer<RefreshResult>();
    _refreshCompleter = completer;

    try {
      final refreshToken = await _tokenStorage.getRefreshToken();
      if (refreshToken == null || refreshToken.isEmpty) {
        completer.complete(RefreshResult.rejected);
        return RefreshResult.rejected;
      }

      final uri = Uri.parse('$baseUrl/auth/refresh');
      final response = await _client.post(
        uri,
        headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
        body: jsonEncode({'refresh_token': refreshToken}),
      ).timeout(const Duration(seconds: 8));

      if (response.statusCode >= 200 && response.statusCode < 300) {
        dynamic jsonResponseBody = jsonDecode(response.body);
        if (jsonResponseBody is Map<String, dynamic> && jsonResponseBody.containsKey('data')) {
          jsonResponseBody = jsonResponseBody['data'];
        }

        if (jsonResponseBody is Map<String, dynamic>) {
          final newAccessToken = jsonResponseBody['access_token'] as String?;
          final newRefreshToken = jsonResponseBody['refresh_token'] as String? ?? refreshToken;

          if (newAccessToken != null && newAccessToken.isNotEmpty) {
            await _tokenStorage.saveTokens(
              accessToken: newAccessToken,
              refreshToken: newRefreshToken,
            );
            debugPrint('Access token successfully refreshed automatically.');
            completer.complete(RefreshResult.success);
            return RefreshResult.success;
          }
        }
        completer.complete(RefreshResult.rejected);
        return RefreshResult.rejected;
      } else if (response.statusCode == 401 || response.statusCode == 403) {
        // Definitive server rejection of the refresh token
        debugPrint('Token refresh rejected with HTTP ${response.statusCode}.');
        completer.complete(RefreshResult.rejected);
        return RefreshResult.rejected;
      } else {
        // 5xx or other transient status
        debugPrint('Token refresh failed with transient server status ${response.statusCode}.');
        completer.complete(RefreshResult.networkFailure);
        return RefreshResult.networkFailure;
      }
    } on SocketException {
      debugPrint('Token refresh failed due to network offline condition.');
      completer.complete(RefreshResult.networkFailure);
      return RefreshResult.networkFailure;
    } on TimeoutException {
      debugPrint('Token refresh timed out.');
      completer.complete(RefreshResult.networkFailure);
      return RefreshResult.networkFailure;
    } catch (e) {
      debugPrint('Token refresh error: $e');
      completer.complete(RefreshResult.networkFailure);
      return RefreshResult.networkFailure;
    } finally {
      _refreshCompleter = null;
    }
  }

  dynamic _handleResponse(http.Response response, {bool requireAuth = false}) {
    dynamic jsonResponseBody;
    try {
      jsonResponseBody = jsonDecode(response.body);
    } catch (_) {
      throw ApiException(
        'Server error: invalid response format (${response.statusCode})',
        statusCode: response.statusCode,
      );
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (jsonResponseBody is Map<String, dynamic> && jsonResponseBody.containsKey('data')) {
        return jsonResponseBody['data'] ?? jsonResponseBody;
      }
      return jsonResponseBody;
    }

    String errorMessage = 'An unexpected error occurred';
    if (jsonResponseBody is Map<String, dynamic>) {
      if (jsonResponseBody['message'] != null) {
        errorMessage = jsonResponseBody['message'].toString();
      } else if (jsonResponseBody['detail'] != null) {
        final detail = jsonResponseBody['detail'];
        if (detail is String) {
          errorMessage = detail;
        } else if (detail is List && detail.isNotEmpty) {
          final firstErr = detail.first;
          errorMessage = firstErr['msg'] ?? detail.toString();
        }
      } else if (jsonResponseBody['error'] != null) {
        final err = jsonResponseBody['error'];
        if (err is Map && err['message'] != null) {
          errorMessage = err['message'].toString();
        } else {
          errorMessage = err.toString();
        }
      }
    }

    if (response.statusCode == 401) {
      throw UnauthenticatedException(errorMessage);
    }

    throw ApiException(
      errorMessage,
      statusCode: response.statusCode,
      data: jsonResponseBody,
    );
  }
}

