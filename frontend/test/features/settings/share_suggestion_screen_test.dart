import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:amaal_tracker/features/home/presentation/providers/home_state_provider.dart';
import 'package:amaal_tracker/features/settings/data/datasources/suggestion_service.dart';
import 'package:amaal_tracker/features/settings/presentation/providers/suggestion_provider.dart';
import 'package:amaal_tracker/features/settings/presentation/screens/share_suggestion_screen.dart';

class _FakeHomeNotifier extends StateNotifier<HomeState> implements HomeNotifier {
  _FakeHomeNotifier()
      : super(const HomeState(hijriDate: '', gregorianDate: ''));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SuggestionService Tests', () {
    test('submitSuggestion handles successful submission', () async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'success': true,
            'message': 'Suggestion submitted successfully!',
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final service = SuggestionService(
        client: mockClient,
        accessKey: 'test-access-key-123',
      );
      final result = await service.submitSuggestion(
        category: SuggestionCategory.featureRequest,
        description: 'Please add dark mode',
        emailConsent: true,
        userEmail: 'user@example.com',
        userName: 'Ahmad',
      );

      expect(result.isSuccess, isTrue);
      expect(result.message, 'Suggestion submitted successfully!');
    });

    test('submitSuggestion handles failed submission with error message', () async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'success': false,
            'message': 'Rate limit exceeded.',
          }),
          429,
          headers: {'content-type': 'application/json'},
        );
      });

      final service = SuggestionService(
        client: mockClient,
        accessKey: 'test-access-key-123',
      );
      final result = await service.submitSuggestion(
        category: SuggestionCategory.bugReport,
        description: 'Audio crashes on play',
        emailConsent: false,
      );

      expect(result.isSuccess, isFalse);
      expect(result.message, 'Rate limit exceeded.');
    });
  });

  group('ShareSuggestionScreen UI Tests', () {
    testWidgets('renders all screen elements accurately', (tester) async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({'success': true, 'message': 'OK'}),
          200,
        );
      });

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            homeStateProvider.overrideWith((ref) => _FakeHomeNotifier()),
            suggestionServiceProvider.overrideWithValue(
              SuggestionService(client: mockClient, accessKey: 'test-key'),
            ),
          ],
          child: const MaterialApp(
            home: ShareSuggestionScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verify Header
      expect(find.text('Share a Suggestion'), findsOneWidget);
      expect(find.text('Request a feature or report a bug'), findsOneWidget);

      // Verify Category Selector
      expect(find.text('Request Feature'), findsOneWidget);
      expect(find.text('Report a Bug'), findsOneWidget);

      // Verify Suggestion Text Input
      expect(find.text('Your Suggestion'), findsOneWidget);
      expect(find.text('0/1000'), findsOneWidget);

      // Verify Consent Box
      expect(
        find.text(
          'Allow us to contact you via email for updates or more details about your request.',
        ),
        findsOneWidget,
      );

      // Verify Send Button
      expect(find.text('Send'), findsOneWidget);
    });

    testWidgets('switching category toggles selected state and hint text', (tester) async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({'success': true, 'message': 'OK'}),
          200,
        );
      });

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            homeStateProvider.overrideWith((ref) => _FakeHomeNotifier()),
            suggestionServiceProvider.overrideWithValue(
              SuggestionService(client: mockClient, accessKey: 'test-key'),
            ),
          ],
          child: const MaterialApp(
            home: ShareSuggestionScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Tap 'Report a Bug'
      await tester.tap(find.text('Report a Bug'));
      await tester.pumpAndSettle();

      expect(find.text('Issue Description'), findsOneWidget);

      // Tap 'Request Feature'
      await tester.tap(find.text('Request Feature'));
      await tester.pumpAndSettle();

      expect(find.text('Your Suggestion'), findsOneWidget);
    });

    testWidgets('entering text updates character counter and allows submission', (tester) async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'success': true,
            'message': 'Suggestion submitted successfully!',
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            homeStateProvider.overrideWith((ref) => _FakeHomeNotifier()),
            suggestionServiceProvider.overrideWithValue(
              SuggestionService(client: mockClient, accessKey: 'test-key'),
            ),
          ],
          child: const MaterialApp(
            home: ShareSuggestionScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      final textField = find.byType(TextField);
      await tester.enterText(textField, 'Please add widget support');
      await tester.pumpAndSettle();

      expect(find.text('25/1000'), findsOneWidget);

      // Scroll Send button into view
      await tester.ensureVisible(find.text('Send'));
      await tester.pumpAndSettle();

      // Tap Send
      await tester.tap(find.text('Send'));
      await tester.pumpAndSettle();

      // Form cleared on success
      expect(find.text('0/1000'), findsOneWidget);
      expect(find.text('Suggestion submitted successfully!'), findsOneWidget);
    });
  });
}
