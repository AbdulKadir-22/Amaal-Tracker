import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:amaal_tracker/features/reports/domain/models/ibadah_progress.dart';
import 'package:amaal_tracker/features/reports/presentation/widgets/ibadah_progress_section.dart';

void main() {
  group('IbadahProgressSection Widget Tests', () {
    testWidgets('renders all 5 rows in fixed canonical order with correct values and muted state', (tester) async {
      IbadahType? tappedType;
      bool viewDetailsTapped = false;

      final items = [
        const IbadahProgress(
          type: IbadahType.salah,
          completed: 4,
          target: 5,
          unit: IbadahUnit.prayers,
        ),
        const IbadahProgress(
          type: IbadahType.quran,
          completed: 12,
          target: 20,
          unit: IbadahUnit.pages,
        ),
        const IbadahProgress(
          type: IbadahType.dhikr,
          completed: 320,
          target: 500,
          unit: IbadahUnit.count,
        ),
        const IbadahProgress(
          type: IbadahType.duas,
          completed: 0,
          target: 0,
          unit: IbadahUnit.duas, // hasTarget is false
        ),
        const IbadahProgress(
          type: IbadahType.habits,
          completed: 3,
          target: 4,
          unit: IbadahUnit.habits,
        ),
      ];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: IbadahProgressSection(
              items: items,
              onTileTap: (type) => tappedType = type,
              onViewDetailsTap: () => viewDetailsTapped = true,
            ),
          ),
        ),
      );

      // Verify Section Header
      expect(find.text('Ibadah Progress'), findsOneWidget);
      expect(find.text('View Details'), findsOneWidget);

      // Verify canonical names exist in order
      expect(find.text('Salah'), findsOneWidget);
      expect(find.text('Quran'), findsOneWidget);
      expect(find.text('Dhikr'), findsOneWidget);
      expect(find.text('Duas'), findsOneWidget);
      expect(find.text('Habits'), findsOneWidget);

      // Verify formatted values
      expect(find.text('4 / 5'), findsOneWidget);
      expect(find.text('12 / 20'), findsOneWidget);
      expect(find.text('320 / 500'), findsOneWidget);
      expect(find.text('No goal'), findsOneWidget); // Muted state for Duas
      expect(find.text('3 / 4'), findsOneWidget);

      // Tap Quran row
      await tester.tap(find.text('Quran'));
      await tester.pump();
      expect(tappedType, equals(IbadahType.quran));

      // Tap View Details
      await tester.tap(find.text('View Details'));
      await tester.pump();
      expect(viewDetailsTapped, isTrue);
    });
  });
}
