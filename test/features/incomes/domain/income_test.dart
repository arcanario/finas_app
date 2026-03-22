import 'package:flutter_test/flutter_test.dart';
import 'package:finas_app/features/incomes/domain/income.dart';

void main() {
  group('Income Domain Model', () {
    final tDate = DateTime(2024, 1, 1);
    final tIncome = Income(
      id: '1',
      name: 'Salário',
      amount: 5000.0,
      resetDay: 5,
      amountHistory: [
        IncomeAmountChange(amount: 5000.0, effectiveFrom: tDate),
      ],
      resetDayHistory: [
        IncomeResetDayChange(resetDay: 5, effectiveFrom: tDate),
      ],
      resetRule: 'custom',
      createdAt: tDate,
    );

    test('fromMap/toMap should be consistent', () {
      final map = tIncome.toMap();
      final result = Income.fromMap(map);
      
      expect(result.id, tIncome.id);
      expect(result.name, tIncome.name);
      expect(result.amount, tIncome.amount);
      expect(result.resetDay, tIncome.resetDay);
    });

    test('amountForMonth should return historical amount', () {
      final income = tIncome.copyWith(
        amountHistory: [
          IncomeAmountChange(amount: 5000.0, effectiveFrom: DateTime(2024, 1, 1)),
          IncomeAmountChange(amount: 6000.0, effectiveFrom: DateTime(2024, 6, 1)),
        ],
      );

      expect(income.amountForMonth(DateTime(2024, 3)), 5000.0);
      expect(income.amountForMonth(DateTime(2024, 8)), 6000.0);
    });

    test('resetDayForMonth should return historical reset day', () {
      final income = tIncome.copyWith(
        resetDayHistory: [
          IncomeResetDayChange(resetDay: 5, effectiveFrom: DateTime(2024, 1, 1)),
          IncomeResetDayChange(resetDay: 10, effectiveFrom: DateTime(2024, 6, 1)),
        ],
      );

      expect(income.resetDayForMonth(DateTime(2024, 3)), 5);
      expect(income.resetDayForMonth(DateTime(2024, 8)), 10);
    });

    test('business day calculation (first and fifth)', () {
      final incomeFirst = tIncome.copyWith(resetRule: 'firstBusiness');
      final incomeFifth = tIncome.copyWith(resetRule: 'fifthBusiness');

      // May 2024: 1st is Wednesday (1st business), 7th is Tuesday (5th business)
      // 1(W), 2(T), 3(F), 4(Sat), 5(Sun), 6(M), 7(T)
      expect(incomeFirst.resetDayForMonth(DateTime(2024, 5)), 1);
      expect(incomeFifth.resetDayForMonth(DateTime(2024, 5)), 7);
    });
  });
}
