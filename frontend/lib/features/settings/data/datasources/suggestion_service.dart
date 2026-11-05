import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

enum SuggestionCategory {
  featureRequest('Feature Request', 'Request Feature'),
  bugReport('Bug Report', 'Report a Bug');

  final String label;
  final String buttonLabel;
  const SuggestionCategory(this.label, this.buttonLabel);
}

class SuggestionSubmissionResult {
  final bool isSuccess;
  final String message;

  const SuggestionSubmissionResult({
    required this.isSuccess,
    required this.message,
  });
}

class SuggestionService {
  static const String _web3formsUrl = 'https://api.web3forms.com/submit';
  static const String destinationEmail = 'amaal@neargrab.in';

  final http.Client _client;
  final String? _customAccessKey;

  SuggestionService({
    http.Client? client,
    String? accessKey,
  })  : _client = client ?? http.Client(),
        _customAccessKey = accessKey;

  /// Retrieves the Web3Forms access key from the .env environment.
  String? get accessKey {
    if (_customAccessKey != null && _customAccessKey.isNotEmpty) {
      return _customAccessKey;
    }
    try {
      return dotenv.env['VITE_WEB3FORMS_ACCESS_KEY'] ??
          dotenv.env['WEB3FORMS_ACCESS_KEY'];
    } catch (_) {
      return null;
    }
  }

  /// Submits the text-only suggestion / bug report ticket.
  Future<SuggestionSubmissionResult> submitSuggestion({
    required SuggestionCategory category,
    required String description,
    required bool emailConsent,
    String? userEmail,
    String? userName,
  }) async {
    final key = accessKey;
    if (key == null || key.trim().isEmpty) {
      return const SuggestionSubmissionResult(
        isSuccess: false,
        message: 'Web3Forms access key is not configured in .env',
      );
    }

    try {
      final subject = 'Amaal Tracker Suggestion: ${category.label}';
      final consentText = emailConsent
          ? 'Yes - User granted permission to be contacted via email regarding this request.'
          : 'No - User did not grant email communication consent.';

      final Map<String, dynamic> body = {
        'access_key': key,
        'subject': subject,
        'from_name': 'Amaal Tracker Suggestions',
        'to_email': destinationEmail,
        'category': category.label,
        'description': description,
        'email_consent': consentText,
      };

      if (userEmail != null && userEmail.trim().isNotEmpty) {
        body['user_email'] = userEmail.trim();
        body['replyto'] = userEmail.trim();
      }
      if (userName != null && userName.trim().isNotEmpty) {
        body['user_name'] = userName.trim();
      }

      final response = await _client.post(
        Uri.parse(_web3formsUrl),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(body),
      );

      Map<String, dynamic>? responseData;
      try {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          responseData = decoded;
        }
      } catch (_) {
        // If response is not JSON or is HTML
      }

      if (response.statusCode >= 200 && response.statusCode < 300) {
        if (responseData != null && responseData['success'] == true) {
          return SuggestionSubmissionResult(
            isSuccess: true,
            message: responseData['message'] as String? ?? 'Suggestion submitted successfully!',
          );
        } else if (response.body.contains('Form submitted successfully') ||
            response.body.contains('success')) {
          return const SuggestionSubmissionResult(
            isSuccess: true,
            message: 'Suggestion submitted successfully!',
          );
        }
      }

      final errorMessage = responseData?['message'] as String? ??
          'Failed to submit suggestion. Please try again.';
      return SuggestionSubmissionResult(
        isSuccess: false,
        message: errorMessage,
      );
    } catch (e) {
      return SuggestionSubmissionResult(
        isSuccess: false,
        message: 'An error occurred: ${e.toString()}',
      );
    }
  }
}
