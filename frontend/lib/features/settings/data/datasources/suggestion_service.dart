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
  static const String _resendApiUrl = 'https://api.resend.com/emails';
  static const String _web3formsUrl = 'https://api.web3forms.com/submit';
  static const String destinationEmail = 'amaal@neargrab.in';

  final http.Client _client;
  final String? _customResendKey;
  final String? _customWeb3FormsKey;

  SuggestionService({
    http.Client? client,
    String? resendKey,
    String? web3formsKey,
    String? accessKey,
  })  : _client = client ?? http.Client(),
        _customResendKey = resendKey ?? accessKey,
        _customWeb3FormsKey = web3formsKey;

  /// Retrieves the Resend API key.
  String? get resendApiKey {
    if (_customResendKey != null && _customResendKey.isNotEmpty) {
      return _customResendKey;
    }
    try {
      return dotenv.env['RESEND_API_KEY'];
    } catch (_) {
      return null;
    }
  }

  /// Retrieves the sender email address for Resend.
  String get resendFromEmail {
    try {
      return dotenv.env['RESEND_FROM_EMAIL'] ?? 'no-reply@amaal.neargrab.in';
    } catch (_) {
      return 'no-reply@amaal.neargrab.in';
    }
  }

  /// Retrieves the Web3Forms access key as fallback.
  String? get web3FormsKey {
    if (_customWeb3FormsKey != null && _customWeb3FormsKey.isNotEmpty) {
      return _customWeb3FormsKey;
    }
    try {
      return dotenv.env['VITE_WEB3FORMS_ACCESS_KEY'] ??
          dotenv.env['WEB3FORMS_ACCESS_KEY'];
    } catch (_) {
      return null;
    }
  }

  /// Submits the suggestion / bug report.
  Future<SuggestionSubmissionResult> submitSuggestion({
    required SuggestionCategory category,
    required String description,
    required bool emailConsent,
    String? userEmail,
    String? userName,
    DateTime? submissionTime,
  }) async {
    final now = submissionTime ?? DateTime.now();

    // 1. Primary: Send via Resend with exact customized HTML Template
    final resendKey = resendApiKey;
    if (resendKey != null && resendKey.trim().isNotEmpty) {
      try {
        final result = await _sendViaResend(
          apiKey: resendKey.trim(),
          category: category,
          description: description,
          emailConsent: emailConsent,
          userEmail: userEmail,
          userName: userName,
          timestamp: now,
        );
        if (result.isSuccess) {
          return result;
        }

        // If Web3Forms fallback is available, fall back. Otherwise return Resend's error.
        final w3Key = web3FormsKey;
        if (w3Key == null || w3Key.trim().isEmpty) {
          return result;
        }
      } catch (_) {
        // Fall back to Web3Forms if Resend request throws network error
      }
    }

    // 2. Fallback: Send via Web3Forms if Resend is unavailable
    final w3Key = web3FormsKey;
    if (w3Key != null && w3Key.trim().isNotEmpty) {
      return await _sendViaWeb3Forms(
        key: w3Key.trim(),
        category: category,
        description: description,
        emailConsent: emailConsent,
        userEmail: userEmail,
        userName: userName,
      );
    }

    return const SuggestionSubmissionResult(
      isSuccess: false,
      message: 'Email service is not configured. Please check your network or try again.',
    );
  }

  /// Sends rich, beautifully formatted HTML email through Resend API.
  Future<SuggestionSubmissionResult> _sendViaResend({
    required String apiKey,
    required SuggestionCategory category,
    required String description,
    required bool emailConsent,
    String? userEmail,
    String? userName,
    required DateTime timestamp,
  }) async {
    final isBug = category == SuggestionCategory.bugReport;
    final subject = isBug
        ? 'A new bug report has been submitted'
        : 'A new feature request has been submitted';

    final htmlContent = _buildHtmlEmail(
      category: category,
      description: description,
      emailConsent: emailConsent,
      userEmail: userEmail,
      userName: userName,
      timestamp: timestamp,
    );

    final Map<String, dynamic> payload = {
      'from': 'Amaal Tracker <$resendFromEmail>',
      'to': [destinationEmail],
      'subject': subject,
      'html': htmlContent,
    };

    if (userEmail != null && userEmail.trim().isNotEmpty) {
      payload['reply_to'] = userEmail.trim();
    }

    final response = await _client.post(
      Uri.parse(_resendApiUrl),
      headers: {
        'Authorization': 'Bearer $apiKey',
        'Content-Type': 'application/json',
      },
      body: jsonEncode(payload),
    );

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return const SuggestionSubmissionResult(
        isSuccess: true,
        message: 'Suggestion submitted successfully!',
      );
    } else {
      String errorMsg = 'Failed to submit suggestion.';
      try {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic> && decoded['message'] != null) {
          errorMsg = decoded['message'] as String;
        }
      } catch (_) {}
      return SuggestionSubmissionResult(
        isSuccess: false,
        message: errorMsg,
      );
    }
  }

  /// Generates the HTML template matching the UI specification.
  String _buildHtmlEmail({
    required SuggestionCategory category,
    required String description,
    required bool emailConsent,
    String? userEmail,
    String? userName,
    required DateTime timestamp,
  }) {
    final isBug = category == SuggestionCategory.bugReport;
    final categoryLabel = category.label;
    final categoryColor = isBug ? '#C5221F' : '#C09B42';
    final categoryHighlightWord = isBug ? 'bug report' : 'feature request';

    // Format Date & Time: "05 Nov 2026", "09:24 PM"
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    final dayStr = timestamp.day.toString().padLeft(2, '0');
    final monthStr = months[timestamp.month - 1];
    final yearStr = timestamp.year.toString();
    final dateFormatted = '$dayStr $monthStr $yearStr';

    final int hour12 = timestamp.hour == 0
        ? 12
        : (timestamp.hour > 12 ? timestamp.hour - 12 : timestamp.hour);
    final minuteStr = timestamp.minute.toString().padLeft(2, '0');
    final amPm = timestamp.hour >= 12 ? 'PM' : 'AM';
    final timeFormatted = '${hour12.toString().padLeft(2, '0')}:$minuteStr $amPm';

    final displayName = (userName != null && userName.trim().isNotEmpty)
        ? _escapeHtml(userName.trim())
        : 'Amaal User';
    final displayEmail = (userEmail != null && userEmail.trim().isNotEmpty)
        ? _escapeHtml(userEmail.trim())
        : 'No email provided';

    final escapedDescription = _escapeHtml(description).replaceAll('\n', '<br>');

    final consentTitle = emailConsent
        ? 'Email Contact Permitted'
        : 'Email Contact Not Permitted';
    final consentDesc = emailConsent
        ? 'The user agreed to be contacted via email regarding this request.'
        : 'The user requested not to be contacted via email.';
    final consentBg = emailConsent ? '#ECFDF3' : '#F8FAFC';
    final consentBorder = emailConsent ? '#D1FADF' : '#E2E8F0';
    final consentTitleColor = emailConsent ? '#027A48' : '#64748B';
    final consentBadgeBg = emailConsent ? '#12B76A' : '#94A3B8';
    final consentSymbol = emailConsent ? '&#10003;' : '&#10005;';

    return '''
<!DOCTYPE html>
<html>
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Amaal Tracker Support Request</title>
</head>
<body style="margin: 0; padding: 30px 15px; background-color: #F8F9FA; font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Helvetica, Arial, sans-serif; color: #1E293B; line-height: 1.5;">

  <table align="center" border="0" cellpadding="0" cellspacing="0" width="100%" style="max-width: 580px; background-color: #FFFFFF; border-radius: 24px; overflow: hidden; box-shadow: 0 4px 20px rgba(0,0,0,0.06); border: 1px solid #F1F5F9;">
    
    <!-- Top Emerald Curved Header (Without Logo) -->
    <tr>
      <td style="background: linear-gradient(135deg, #062615 0%, #0F3820 100%); padding: 36px 24px 32px 24px; text-align: center;">
        <table align="center" border="0" cellpadding="0" cellspacing="0">
          <tr>
            <td style="text-align: center; color: #FFFFFF; font-size: 20px; font-weight: 700; letter-spacing: 0.5px;">
              &#127769;
            </td>
          </tr>
        </table>
      </td>
    </tr>

    <!-- Main Content Area -->
    <tr>
      <td style="padding: 28px 32px 36px 32px;">
        
        <!-- Badge Section -->
        <table align="center" border="0" cellpadding="0" cellspacing="0" width="100%" style="margin-bottom: 16px;">
          <tr>
            <td style="text-align: center;">
              <span style="font-size: 11px; font-weight: 800; letter-spacing: 2px; text-transform: uppercase; color: #475467;">
                NEW SUPPORT REQUEST
              </span>
            </td>
          </tr>
        </table>

        <!-- Main Heading -->
        <h1 style="margin: 0 0 8px 0; font-size: 24px; font-weight: 800; text-align: center; color: #0F172A; line-height: 1.3;">
          A new <span style="color: $categoryColor;">$categoryHighlightWord</span> has been submitted
        </h1>
        <p style="margin: 0 0 24px 0; font-size: 14px; text-align: center; color: #64748B;">
          A user has shared an issue with Amaal Tracker. Review the details below.
        </p>

        <!-- Category & Date Pill Bar -->
        <table border="0" cellpadding="0" cellspacing="0" width="100%" style="background-color: #FFFFFF; border: 1px solid #E2E8F0; border-radius: 14px; margin-bottom: 24px; padding: 12px 16px;">
          <tr>
            <td align="center" style="font-size: 13.5px; font-weight: 700; color: $categoryColor; padding: 4px 8px;">
              ${isBug ? '&#128030;' : '&#10024;'} $categoryLabel
            </td>
            <td width="1" style="background-color: #E2E8F0;"></td>
            <td align="center" style="font-size: 13.5px; font-weight: 600; color: #475467; padding: 4px 8px;">
              &#128197; $dateFormatted
            </td>
            <td width="1" style="background-color: #E2E8F0;"></td>
            <td align="center" style="font-size: 13.5px; font-weight: 600; color: #475467; padding: 4px 8px;">
              &#128338; $timeFormatted
            </td>
          </tr>
        </table>

        <!-- Request Details Section -->
        <table border="0" cellpadding="0" cellspacing="0" width="100%" style="background-color: #FAFAFA; border: 1px solid #EAEAEA; border-radius: 16px; margin-bottom: 16px; overflow: hidden;">
          <tr>
            <td style="padding: 18px 20px;">
              <div style="font-size: 15px; font-weight: 700; color: #0F172A; margin-bottom: 12px;">
                <span style="display: inline-block; background-color: #E8F5E9; color: #2E7D32; border-radius: 6px; padding: 2px 6px; font-size: 13px; margin-right: 6px;">&#128196;</span> Request Details
              </div>
              <div style="font-size: 13px; font-weight: 700; color: #475467; margin-bottom: 6px;">
                Description
              </div>
              <div style="background-color: #FFFFFF; border: 1px solid #E2E8F0; border-radius: 12px; padding: 14px 16px; font-size: 13.5px; line-height: 1.6; color: #1E293B;">
                $escapedDescription
              </div>
            </td>
          </tr>
        </table>

        <!-- User Profile Card -->
        <table border="0" cellpadding="0" cellspacing="0" width="100%" style="background-color: #FAFAFA; border: 1px solid #EAEAEA; border-radius: 16px; margin-bottom: 16px; padding: 14px 18px;">
          <tr>
            <td width="42" valign="middle">
              <div style="width: 38px; height: 38px; background-color: #E8F5E9; border-radius: 50%; text-align: center; line-height: 38px; font-size: 16px; color: #2E7D32;">
                &#128100;
              </div>
            </td>
            <td style="padding-left: 12px;" valign="middle">
              <div style="font-size: 15px; font-weight: 700; color: #0F172A; line-height: 1.2;">
                $displayName
              </div>
              <div style="font-size: 13px; color: #64748B; margin-top: 2px;">
                $displayEmail
              </div>
            </td>
          </tr>
        </table>

        <!-- Email Consent Banner -->
        <table border="0" cellpadding="0" cellspacing="0" width="100%" style="background-color: $consentBg; border: 1px solid $consentBorder; border-radius: 16px; margin-bottom: 28px; padding: 14px 18px;">
          <tr>
            <td width="36" valign="middle">
              <div style="width: 26px; height: 26px; background-color: $consentBadgeBg; border-radius: 50%; text-align: center; line-height: 26px; font-size: 14px; color: #FFFFFF; font-weight: 700;">
                $consentSymbol
              </div>
            </td>
            <td style="padding-left: 10px;" valign="middle">
              <div style="font-size: 14px; font-weight: 700; color: $consentTitleColor; line-height: 1.2;">
                $consentTitle
              </div>
              <div style="font-size: 12.5px; color: #475467; margin-top: 3px;">
                $consentDesc
              </div>
            </td>
          </tr>
        </table>

        <!-- Footer -->
        <table align="center" border="0" cellpadding="0" cellspacing="0" width="100%">
          <tr>
            <td style="text-align: center; padding-top: 8px; border-top: 1px solid #F1F5F9;">
              <p style="margin: 0 0 4px 0; font-size: 13px; font-weight: 700; color: #0F172A;">
                Amaal Tracker &bull; Built with care
              </p>
              <p style="margin: 0; font-size: 12px; color: #94A3B8;">
                This is an automated notification. Please do not reply to this email.
              </p>
            </td>
          </tr>
        </table>

      </td>
    </tr>
  </table>

</body>
</html>
''';
  }

  /// Sends plain text payload via Web3Forms (fallback).
  Future<SuggestionSubmissionResult> _sendViaWeb3Forms({
    required String key,
    required SuggestionCategory category,
    required String description,
    required bool emailConsent,
    String? userEmail,
    String? userName,
  }) async {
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

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return const SuggestionSubmissionResult(
          isSuccess: true,
          message: 'Suggestion submitted successfully!',
        );
      }

      return const SuggestionSubmissionResult(
        isSuccess: false,
        message: 'Failed to submit suggestion. Please try again.',
      );
    } catch (e) {
      return SuggestionSubmissionResult(
        isSuccess: false,
        message: 'An error occurred: ${e.toString()}',
      );
    }
  }

  String _escapeHtml(String text) {
    return text
        .replaceAll('&', '&amp;')
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;')
        .replaceAll('"', '&quot;')
        .replaceAll("'", '&#039;');
  }
}
