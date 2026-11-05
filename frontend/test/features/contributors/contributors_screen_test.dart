import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:amaal_tracker/features/contributors/data/contributors_repository.dart';
import 'package:amaal_tracker/features/contributors/presentation/screens/contributors_listing_screen.dart';
import 'package:amaal_tracker/features/contributors/presentation/screens/contributor_details_screen.dart';
import 'package:amaal_tracker/features/home/presentation/providers/home_state_provider.dart';

class _FakeHomeNotifier extends StateNotifier<HomeState> implements HomeNotifier {
  _FakeHomeNotifier()
      : super(const HomeState(hijriDate: '', gregorianDate: ''));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final mockContributors = [
    const Contributor(
      id: 'abdulkadir-shaikh',
      name: 'Abdulkadir Shaikh',
      role: 'App Developer',
      roleIcon: 'code',
      avatar: 'assets/images/contributers/abdulkadir-avatar.webp',
      summary: 'Developing and maintaining the mobile application, backend and core features.',
      about: 'Developing and maintaining the mobile application, backend and core features of Amaal Tracker.',
      contributions: [
        'Built and maintained the Flutter application.',
        'Designed and implemented core APIs and services.',
      ],
      links: [
        ContributorLink(
          type: 'website',
          label: 'abdulkadir.in',
          url: 'https://abdulkadir.in',
        ),
        ContributorLink(
          type: 'github',
          label: 'GitHub',
          url: 'https://github.com/abdulkadir',
        ),
        ContributorLink(
          type: 'linkedin',
          label: 'LinkedIn',
          url: 'https://linkedin.com/in/abdulkadir',
        ),
      ],
    ),
    const Contributor(
      id: 'alfisha-ansari',
      name: 'Alfisha Ansari',
      role: 'UI/UX Designer',
      roleIcon: 'design',
      avatar: 'assets/images/contributers/alfisha-avatar.webp',
      summary: 'Designed the complete UI/UX, user flows and design system for Amaal Tracker.',
      about: 'Designed the complete UI/UX, user flows and design system for Amaal Tracker.',
      contributions: [
        'Designed the complete mobile application UI/UX flows in Figma.',
      ],
      links: [
        ContributorLink(
          type: 'linkedin',
          label: 'LinkedIn',
          url: 'https://linkedin.com/in/alfisha-ansari',
        ),
      ],
    ),
  ];

  group('Contributors Section Tests', () {
    testWidgets('ContributorsListingScreen displays contributor cards and header info',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            homeStateProvider.overrideWith((ref) => _FakeHomeNotifier()),
            contributorsProvider.overrideWith((ref) => Future.value(mockContributors)),
          ],
          child: const MaterialApp(
            home: ContributorsListingScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verify title & subtitle
      expect(find.text('Contributors'), findsOneWidget);
      expect(find.text('The people behind Amaal Tracker'), findsOneWidget);

      // Verify pill count
      expect(find.text('2 contributors'), findsOneWidget);

      // Verify contributor names
      expect(find.text('Abdulkadir Shaikh'), findsOneWidget);
      expect(find.text('Alfisha Ansari'), findsOneWidget);

      // Verify roles
      expect(find.text('App Developer'), findsOneWidget);
      expect(find.text('UI/UX Designer'), findsOneWidget);

      // Verify footer text
      expect(
        find.text('Tap to explore their contributions.'),
        findsOneWidget,
      );
    });

    testWidgets('ContributorDetailsScreen displays profile details, about, contributions, and links',
        (WidgetTester tester) async {
      final sampleContributor = mockContributors.first;

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            homeStateProvider.overrideWith((ref) => _FakeHomeNotifier()),
            contributorsProvider.overrideWith((ref) => Future.value(mockContributors)),
          ],
          child: MaterialApp(
            home: ContributorDetailsScreen(
              contributorId: sampleContributor.id,
              initialContributor: sampleContributor,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verify contributor name and role
      expect(find.text('Abdulkadir Shaikh'), findsOneWidget);
      expect(find.text('App Developer'), findsOneWidget);

      // Verify sections
      expect(find.text('About'), findsOneWidget);
      expect(find.text('Contributions'), findsOneWidget);
      expect(find.text('Links'), findsOneWidget);

      // Verify contributions content
      expect(find.text('Built and maintained the Flutter application.'), findsOneWidget);
      expect(find.text('Designed and implemented core APIs and services.'), findsOneWidget);

      // Verify links
      expect(find.text('abdulkadir.in'), findsOneWidget);
      expect(find.text('GitHub'), findsOneWidget);
      expect(find.text('LinkedIn'), findsOneWidget);
    });
  });
}
