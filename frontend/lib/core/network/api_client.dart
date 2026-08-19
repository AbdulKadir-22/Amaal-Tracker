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

class ApiClient {
  final http.Client _client;
  final TokenStorage _tokenStorage;
  bool _isRefreshing = false;

  ApiClient({http.Client? client, TokenStorage? tokenStorage})
      : _client = client ?? http.Client(),
        _tokenStorage = tokenStorage ?? TokenStorage();

  String get baseUrl {
    final url = dotenv.env['API_BASE_URL'];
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
      if (endpoint == '/auth/refresh' || !requireAuth || _isRefreshing) {
        await _tokenStorage.clearTokens();
        rethrow;
      }

      // Attempt automatic token refresh
      final refreshSuccess = await attemptTokenRefresh();
      if (refreshSuccess) {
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
      } else {
        await _tokenStorage.clearTokens();
        throw UnauthenticatedException(
          'Failed to refresh access session. Please log in again.',
        );
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Unexpected error occurred: ${e.toString()}');
    }
  }

  Future<bool> attemptTokenRefresh() async {
    if (_isRefreshing) return false;
    _isRefreshing = true;

    try {
      final refreshToken = await _tokenStorage.getRefreshToken();
      if (refreshToken == null || refreshToken.isEmpty) {
        _isRefreshing = false;
        return false;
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
            _isRefreshing = false;
            return true;
          }
        }
      }
    } on SocketException {
      debugPrint('Token refresh failed due to network offline condition.');
    } catch (e) {
      debugPrint('Token refresh error: $e');
    } finally {
      _isRefreshing = false;
    }

    return false;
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

