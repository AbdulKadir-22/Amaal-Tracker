import 'package:flutter_test/flutter_test.dart';
import 'package:amaal_tracker/features/reports/domain/models/ibadah_progress.dart';

void main() {
  group('IbadahProgress', () {
    test('covers five design examples accurately', () {
      // Salah 4/5
      const salah = IbadahProgress(
        type: IbadahType.salah,
        completed: 4,
        target: 5,
        unit: IbadahUnit.prayers,
      );
      expect(salah.ratio, equals(0.8));
      expect(salah.percent, equals(80.0));
      expect(salah.remaining, equals(1));
      expect(salah.isComplete, isFalse);
      expect(salah.hasTarget, isTrue);

      // Quran 12/20 pages
      const quran = IbadahProgress(
        type: IbadahType.quran,
        completed: 12,
        target: 20,
        unit: IbadahUnit.pages,
      );
      expect(quran.ratio, equals(0.6));
      expect(quran.percent, equals(60.0));
      expect(quran.remaining, equals(8));
      expect(quran.isComplete, isFalse);

      // Dhikr 320/500
      const dhikr = IbadahProgress(
        type: IbadahType.dhikr,
        completed: 320,
        target: 500,
        unit: IbadahUnit.count,
      );
      expect(dhikr.ratio, equals(0.64));
      expect(dhikr.percent, equals(64.0));
      expect(dhikr.remaining, equals(180));
      expect(dhikr.isComplete, isFalse);

      // Duas 3/5
      const duas = IbadahProgress(
        type: IbadahType.duas,
        completed: 3,
        target: 5,
        unit: IbadahUnit.duas,
      );
      expect(duas.ratio, equals(0.6));
      expect(duas.percent, equals(60.0));
      expect(duas.remaining, equals(2));
      expect(duas.isComplete, isFalse);

      // Habits 3/4
      const habits = IbadahProgress(
        type: IbadahType.habits,
        completed: 3,
        target: 4,
        unit: IbadahUnit.habits,
      );
      expect(habits.ratio, equals(0.75));
      expect(habits.percent, equals(75.0));
      expect(habits.remaining, equals(1));
      expect(habits.isComplete, isFalse);
    });

    test('target 0 yields 0 ratio, 0 percent, 0 remaining and hasTarget false', () {
      const p = IbadahProgress(
        type: IbadahType.habits,
        completed: 5,
        target: 0,
        unit: IbadahUnit.habits,
      );
      expect(p.ratio, equals(0.0));
      expect(p.percent, equals(0.0));
      expect(p.remaining, equals(0));
      expect(p.hasTarget, isFalse);
      expect(p.isComplete, isFalse);
    });

    test('over-achievement clamps ratio to 1.0 but preserves raw completed value', () {
      // e.g. Dhikr 600/500
      const p = IbadahProgress(
        type: IbadahType.dhikr,
        completed: 600,
        target: 500,
        unit: IbadahUnit.count,
      );
      expect(p.completed, equals(600));
      expect(p.ratio, equals(1.0));
      expect(p.percent, equals(100.0));
      expect(p.remaining, equals(0));
      expect(p.isComplete, isTrue);
    });

    test('value equality and copyWith', () {
      const p1 = IbadahProgress(
        type: IbadahType.salah,
        completed: 5,
        target: 5,
        unit: IbadahUnit.prayers,
      );
      const p2 = IbadahProgress(
        type: IbadahType.salah,
        completed: 5,
        target: 5,
        unit: IbadahUnit.prayers,
      );
      final p3 = p1.copyWith(completed: 4);

      expect(p1, equals(p2));
      expect(p1.hashCode, equals(p2.hashCode));
      expect(p3.completed, equals(4));
    });
  });
}
