import 'dart:convert';
import 'dart:io';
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

class ApiClient {
  final http.Client _client;
  final TokenStorage _tokenStorage;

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
    final uri = Uri.parse('$baseUrl$endpoint');
    try {
      final headers = await _getHeaders(requireAuth: requireAuth);
      final response = await _client.get(uri, headers: headers);
      return _handleResponse(response);
    } on SocketException {
      throw ApiException('Network failure. Please check your internet connection.');
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Unexpected error occurred: ${e.toString()}');
    }
  }

  Future<dynamic> post(
    String endpoint, {
    Map<String, dynamic>? body,
    bool requireAuth = false,
  }) async {
    final uri = Uri.parse('$baseUrl$endpoint');
    try {
      final headers = await _getHeaders(requireAuth: requireAuth);
      final response = await _client.post(
        uri,
        headers: headers,
        body: body != null ? jsonEncode(body) : null,
      );
      return _handleResponse(response);
    } on SocketException {
      throw ApiException('Network failure. Please check your internet connection.');
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Unexpected error occurred: ${e.toString()}');
    }
  }

  Future<dynamic> patch(
    String endpoint, {
    Map<String, dynamic>? body,
    bool requireAuth = true,
  }) async {
    final uri = Uri.parse('$baseUrl$endpoint');
    try {
      final headers = await _getHeaders(requireAuth: requireAuth);
      final response = await _client.patch(
        uri,
        headers: headers,
        body: body != null ? jsonEncode(body) : null,
      );
      return _handleResponse(response);
    } on SocketException {
      throw ApiException('Network failure. Please check your internet connection.');
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Unexpected error occurred: ${e.toString()}');
    }
  }

  dynamic _handleResponse(http.Response response) {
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

    // Handle Error Scenarios (400, 401, 422, 500, etc.)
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
      _tokenStorage.clearTokens();
    }

    throw ApiException(
      errorMessage,
      statusCode: response.statusCode,
      data: jsonResponseBody,
    );
  }
}
