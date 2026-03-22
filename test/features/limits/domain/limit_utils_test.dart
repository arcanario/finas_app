import 'package:flutter_test/flutter_test.dart';
import 'package:finas_app/features/limits/domain/limit.dart';
import 'package:finas_app/features/limits/domain/limit_utils.dart';

void main() {
  group('LimitUtils', () {
    final tDate = DateTime(2024, 1, 1); // Monday
    final baseLimit = Limit(
      id: '1',
      incomeId: 'i1',
      categoryId: null,
      amount: 100,
      period: 'Mensal',
      color: 0,
      isRecurring: true,
      isActive: true,
      startAt: tDate,
      resetOnIncomeDate: true,
      resetDay: 1,
      resetWeekday: null,
      intervalDays: null,
      createdAt: tDate,
    );

    group('daysToReset', () {
      test('Weekly: if today is Monday and reset is Monday, should return 7', () {
        final limit = baseLimit.copyWith(period: 'Semanal', resetWeekday: DateTime.monday);
        final result = LimitUtils.daysToReset(limit, 1, now: DateTime(2024, 1, 1));
        expect(result, 7);
      });

      test('Weekly: if today is Monday and reset is Wednesday, should return 2', () {
        final limit = baseLimit.copyWith(period: 'Semanal', resetWeekday: DateTime.wednesday);
        final result = LimitUtils.daysToReset(limit, 1, now: DateTime(2024, 1, 1));
        expect(result, 2);
      });

      test('Monthly: if today is 1st and reset is 15th, should return 14', () {
        final limit = baseLimit.copyWith(period: 'Mensal', resetOnIncomeDate: false, resetDay: 15);
        final result = LimitUtils.daysToReset(limit, 1, now: DateTime(2024, 1, 1));
        expect(result, 14);
      });

      test('Monthly: if today is 20th and reset is 15th, should return days until 15th next month', () {
        final limit = baseLimit.copyWith(period: 'Mensal', resetOnIncomeDate: false, resetDay: 15);
        // Jan 20 to Feb 15 (2024 is leap year, Jan has 31 days)
        // 11 days left in Jan + 15 days in Feb = 26
        final result = LimitUtils.daysToReset(limit, 1, now: DateTime(2024, 1, 20));
        expect(result, 26);
      });

      test('Monthly: handle February end (clamping)', () {
        final limit = baseLimit.copyWith(period: 'Mensal', resetOnIncomeDate: false, resetDay: 31);
        // Feb 2024 has 29 days. Clamping 31 to 29.
        final result = LimitUtils.daysToReset(limit, 1, now: DateTime(2024, 2, 1));
        expect(result, 28); // Feb 1 to Feb 29
      });

      test('Custom: every 10 days, starting from Jan 1st, today is Jan 5th, should return 6', () {
        final limit = baseLimit.copyWith(
          period: 'Personalizado', 
          intervalDays: 10, 
          startAt: DateTime(2024, 1, 1),
        );
        final result = LimitUtils.daysToReset(limit, 1, now: DateTime(2024, 1, 5));
        expect(result, 6); // Next is Jan 11th. 11 - 5 = 6.
      });
    });

    group('resetLabel', () {
      test('should return correct label for Monthly', () {
        final limit = baseLimit.copyWith(period: 'Mensal', resetOnIncomeDate: true);
        expect(LimitUtils.resetLabel(limit, 15), 'Mensal · dia 15');
      });

      test('should return correct label for Weekly', () {
        final limit = baseLimit.copyWith(period: 'Semanal', resetWeekday: DateTime.friday);
        expect(LimitUtils.resetLabel(limit, 1), 'Semanal · Sexta');
      });

      test('should return correct label for Custom', () {
        final limit = baseLimit.copyWith(period: 'Personalizado', intervalDays: 14);
        expect(LimitUtils.resetLabel(limit, 1), 'Personalizado · a cada 14 dias');
      });
    });
  });
}
