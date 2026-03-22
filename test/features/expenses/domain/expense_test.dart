import 'package:flutter_test/flutter_test.dart';
import 'package:finas_app/features/expenses/domain/expense.dart';

void main() {
  group('Expense Model', () {
    final tDate = DateTime(2023, 1, 1);
    final tExpense = Expense(
      id: '1',
      incomeId: 'inc1',
      categoryId: 'cat1',
      amount: 100.0,
      date: tDate,
      establishmentId: 'est1',
      keywordIds: const ['key1'],
      note: 'Note',
      isRecurring: true,
      useIncomeDateForRecurrence: true,
    );

    test('should return a valid model from Map', () {
      final Map<String, dynamic> map = {
        'id': '1',
        'incomeId': 'inc1',
        'categoryId': 'cat1',
        'amount': 100.0,
        'date': tDate.toIso8601String(),
        'establishmentId': 'est1',
        'keywordIds': ['key1'],
        'note': 'Note',
        'isRecurring': true,
        'useIncomeDateForRecurrence': true,
      };

      final result = Expense.fromMap(map);

      expect(result, tExpense);
    });

    test('should return a Map containing proper data', () {
      final result = tExpense.toMap();

      final expectedMap = {
        'id': '1',
        'incomeId': 'inc1',
        'categoryId': 'cat1',
        'amount': 100.0,
        'date': tDate.toIso8601String(),
        'establishmentId': 'est1',
        'keywordIds': ['key1'],
        'note': 'Note',
        'isRecurring': true,
        'useIncomeDateForRecurrence': true,
      };

      expect(result, expectedMap);
    });

    test('copyWith should return a new object with updated fields', () {
      final result = tExpense.copyWith(amount: 200.0, note: 'New Note');

      expect(result.amount, 200.0);
      expect(result.note, 'New Note');
      expect(result.id, tExpense.id);
    });

    test('Equality should work (Equatable)', () {
      final expense1 = Expense(
        id: '1',
        incomeId: 'inc1',
        categoryId: 'cat1',
        amount: 100.0,
        date: tDate,
      );
      final expense2 = Expense(
        id: '1',
        incomeId: 'inc1',
        categoryId: 'cat1',
        amount: 100.0,
        date: tDate,
      );

      expect(expense1, expense2);
    });
  });
}
