import 'package:flutter_test/flutter_test.dart';
import 'package:finas_app/features/limits/domain/limit.dart';

void main() {
  group('Limit Model', () {
    final tDate = DateTime(2023, 1, 1);
    final tLimit = Limit(
      id: '1',
      incomeId: 'inc1',
      categoryId: 'cat1',
      amount: 500.0,
      period: 'Mensal',
      color: 0xFF000000,
      isRecurring: true,
      isActive: true,
      startAt: tDate,
      resetOnIncomeDate: true,
      resetDay: 15,
      resetWeekday: 1,
      intervalDays: 30,
      createdAt: tDate,
    );

    test('should return a valid model from Map', () {
      final Map<String, dynamic> map = {
        'id': '1',
        'incomeId': 'inc1',
        'categoryId': 'cat1',
        'amount': 500.0,
        'period': 'Mensal',
        'color': 0xFF000000,
        'isRecurring': true,
        'isActive': true,
        'startAt': tDate.toIso8601String(),
        'resetOnIncomeDate': true,
        'resetDay': 15,
        'resetWeekday': 1,
        'intervalDays': 30,
        'createdAt': tDate.toIso8601String(),
      };

      final result = Limit.fromMap(map);

      expect(result.id, tLimit.id);
      expect(result.incomeId, tLimit.incomeId);
      expect(result.categoryId, tLimit.categoryId);
      expect(result.amount, tLimit.amount);
      expect(result.period, tLimit.period);
      expect(result.startAt, tLimit.startAt);
    });

    test('should return a Map containing proper data', () {
      final result = tLimit.toMap();

      final expectedMap = {
        'id': '1',
        'incomeId': 'inc1',
        'categoryId': 'cat1',
        'amount': 500.0,
        'period': 'Mensal',
        'color': 0xFF000000,
        'isRecurring': true,
        'isActive': true,
        'startAt': tDate.toIso8601String(),
        'resetOnIncomeDate': true,
        'resetDay': 15,
        'resetWeekday': 1,
        'intervalDays': 30,
        'createdAt': tDate.toIso8601String(),
      };

      expect(result, expectedMap);
    });

    test('copyWith should return a new object with updated fields', () {
      final result = tLimit.copyWith(amount: 1000.0, isActive: false);

      expect(result.amount, 1000.0);
      expect(result.isActive, false);
      expect(result.id, tLimit.id);
    });
  });
}
