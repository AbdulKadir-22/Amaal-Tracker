import 'dart:convert';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

import '../../../../core/location/location_service.dart';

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
  static const String _ipifyUrl = 'https://api.ipify.org?format=json';
  static const String destinationEmail = 'amaal@neargrab.in';
  static const String appVersion = '1.0.0+1';

  final http.Client _client;
  final LocationService _locationService;
  final String? _customResendKey;

  SuggestionService({
    http.Client? client,
    LocationService? locationService,
    String? resendKey,
    String? accessKey,
  })  : _client = client ?? http.Client(),
        _locationService = locationService ?? const LocationService(),
        _customResendKey = resendKey ?? accessKey;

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

  /// Submits the suggestion / bug report via Resend.
  Future<SuggestionSubmissionResult> submitSuggestion({
    required SuggestionCategory category,
    required String description,
    required bool emailConsent,
    String? userEmail,
    String? userName,
    DateTime? submissionTime,
  }) async {
    final now = submissionTime ?? DateTime.now();

    final resendKey = resendApiKey;
    if (resendKey == null || resendKey.trim().isEmpty) {
      return const SuggestionSubmissionResult(
        isSuccess: false,
        message: 'Email service is not configured. Please check your network or try again.',
      );
    }

    // Gather metadata in parallel without blocking or requesting permissions
    final metadataResults = await Future.wait([
      _fetchPublicIp(),
      _fetchLocationQuietly(),
    ]);
    final ipAddress = metadataResults[0];
    final locationInfo = metadataResults[1];
    final deviceInfo = _getDeviceInfo();

    try {
      return await _sendViaResend(
        apiKey: resendKey.trim(),
        category: category,
        description: description,
        emailConsent: emailConsent,
        userEmail: userEmail,
        userName: userName,
        timestamp: now,
        ipAddress: ipAddress,
        locationInfo: locationInfo,
        appVersion: appVersion,
        deviceInfo: deviceInfo,
      );
    } catch (e) {
      return SuggestionSubmissionResult(
        isSuccess: false,
        message: 'An error occurred: ${e.toString()}',
      );
    }
  }

  /// Fetches the sender's public IP address with a short timeout.
  Future<String> _fetchPublicIp() async {
    try {
      final response = await _client
          .get(Uri.parse(_ipifyUrl))
          .timeout(const Duration(seconds: 3));
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic> && decoded['ip'] is String) {
          return decoded['ip'] as String;
        }
      }
    } catch (_) {}
    return 'Unavailable';
  }

  /// Resolves the sender's coordinates without ever prompting for permission.
  Future<String> _fetchLocationQuietly() async {
    try {
      final result = await _locationService.resolve(requestPermission: false);
      if (result.hasFix) {
        return '${result.latitude!.toStringAsFixed(4)}, ${result.longitude!.toStringAsFixed(4)}';
      }
      switch (result.availability) {
        case LocationAvailability.serviceDisabled:
          return 'Location services disabled';
        case LocationAvailability.permissionDenied:
        case LocationAvailability.permissionDeniedForever:
          return 'Permission not granted';
        case LocationAvailability.unavailable:
        case LocationAvailability.granted:
          return 'Unavailable';
      }
    } catch (_) {
      return 'Unavailable';
    }
  }

  /// Returns a concise description of the device/OS.
  String _getDeviceInfo() {
    if (kIsWeb) return 'Web';
    try {
      return '${Platform.operatingSystem} (${Platform.operatingSystemVersion})';
    } catch (_) {
      return 'Unknown';
    }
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
    required String ipAddress,
    required String locationInfo,
    required String appVersion,
    required String deviceInfo,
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
      ipAddress: ipAddress,
      locationInfo: locationInfo,
      appVersion: appVersion,
      deviceInfo: deviceInfo,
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
    required String ipAddress,
    required String locationInfo,
    required String appVersion,
    required String deviceInfo,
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

        <!-- Device & Environment Card -->
        <table border="0" cellpadding="0" cellspacing="0" width="100%" style="background-color: #FAFAFA; border: 1px solid #EAEAEA; border-radius: 16px; margin-bottom: 16px; padding: 14px 18px;">
          <tr>
            <td>
              <div style="font-size: 13px; font-weight: 700; color: #475467; margin-bottom: 8px;">
                Device &amp; Environment
              </div>
              <table border="0" cellpadding="0" cellspacing="0" width="100%" style="font-size: 12.5px; color: #334155;">
                <tr>
                  <td style="padding: 3px 0; color: #64748B; width: 110px;">IP Address</td>
                  <td style="padding: 3px 0; font-weight: 600;">${_escapeHtml(ipAddress)}</td>
                </tr>
                <tr>
                  <td style="padding: 3px 0; color: #64748B;">Location</td>
                  <td style="padding: 3px 0; font-weight: 600;">${_escapeHtml(locationInfo)}</td>
                </tr>
                <tr>
                  <td style="padding: 3px 0; color: #64748B;">App Version</td>
                  <td style="padding: 3px 0; font-weight: 600;">${_escapeHtml(appVersion)}</td>
                </tr>
                <tr>
                  <td style="padding: 3px 0; color: #64748B;">Device / OS</td>
                  <td style="padding: 3px 0; font-weight: 600;">${_escapeHtml(deviceInfo)}</td>
                </tr>
              </table>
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

  String _escapeHtml(String text) {
    return text
        .replaceAll('&', '&amp;')
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;')
        .replaceAll('"', '&quot;')
        .replaceAll("'", '&#039;');
  }
}
