import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:finas_app/features/expenses/data/expense_repository.dart';
import 'package:finas_app/features/expenses/domain/expense.dart';
import 'package:finas_app/features/incomes/domain/income.dart';
import 'package:finas_app/core/storage/hive_service.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../presentation/test_utils.dart';

void main() {
  group('expandRecurringExpenses', () {
    final income = Income(
      id: 'inc1',
      name: 'Salary',
      amount: 5000.0,
      resetDay: 15,
      amountHistory: const [],
      resetDayHistory: const [],
      resetRule: 'custom',
      createdAt: DateTime(2024, 1, 1),
    );

    test('should include non-recurring expenses within range', () {
      final expense = Expense(
        id: 'exp1',
        incomeId: 'inc1',
        categoryId: 'cat1',
        amount: 100.0,
        date: DateTime(2024, 1, 10),
        isRecurring: false,
      );

      final result = expandRecurringExpenses(
        [expense],
        DateTime(2024, 1, 1),
        DateTime(2024, 1, 31),
        [income],
      );

      expect(result, hasLength(1));
      expect(result[0].id, 'exp1');
    });

    test('should use income date when useIncomeDateForRecurrence is true', () {
      final expense = Expense(
        id: 'exp1',
        incomeId: 'inc1',
        categoryId: 'cat1',
        amount: 100.0,
        date: DateTime(2024, 1, 1),
        isRecurring: true,
        useIncomeDateForRecurrence: true,
      );

      final result = expandRecurringExpenses(
        [expense],
        DateTime(2024, 1, 1),
        DateTime(2024, 3, 31),
        [income],
      );

      expect(result, hasLength(3));
      expect(result[0].date, DateTime(2024, 3, 15));
      expect(result[1].date, DateTime(2024, 2, 15));
      expect(result[2].date, DateTime(2024, 1, 15));
    });

    test('should handle end of month correctly (clamping)', () {
      final expense = Expense(
        id: 'exp1',
        incomeId: 'inc1',
        categoryId: 'cat1',
        amount: 100.0,
        date: DateTime(2024, 1, 31),
        isRecurring: true,
        useIncomeDateForRecurrence: false,
      );

      final result = expandRecurringExpenses(
        [expense],
        DateTime(2024, 1, 1),
        DateTime(2024, 2, 29),
        [income],
      );

      expect(result, hasLength(2));
      expect(result[0].date, DateTime(2024, 2, 29));
      expect(result[1].date, DateTime(2024, 1, 31));
    });
  });

  group('ExpensesNotifier', () {
    setUp(() async {
      await initHiveForTest();
    });

    tearDown(() async {
      await Hive.deleteFromDisk();
    });

    test('add() should update state and box', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(expensesProvider.notifier);
      notifier.add(
        incomeId: 'i1',
        categoryId: 'c1',
        amount: 75.0,
        note: 'Lunch',
        date: DateTime(2024, 1, 1),
      );

      final state = container.read(expensesProvider);
      expect(state, hasLength(1));
      expect(state[0].amount, 75.0);
      expect(state[0].note, 'Lunch');

      final box = HiveService.box(HiveService.expensesBox);
      expect(box.length, 1);
    });

    test('update() should update state and box', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(expensesProvider.notifier);
      notifier.add(incomeId: 'i1', categoryId: 'c1', amount: 50.0);
      
      final expense = container.read(expensesProvider).first;
      final updated = expense.copyWith(amount: 100.0);
      
      notifier.update(updated);

      final state = container.read(expensesProvider);
      expect(state[0].amount, 100.0);

      final box = HiveService.box(HiveService.expensesBox);
      final map = box.get(expense.id);
      expect(map!['amount'], 100.0);
    });

    test('remove() should update state and box', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(expensesProvider.notifier);
      notifier.add(incomeId: 'i1', categoryId: 'c1', amount: 50.0);
      
      final expense = container.read(expensesProvider).first;
      notifier.remove(expense.id);

      expect(container.read(expensesProvider), isEmpty);
      expect(HiveService.box(HiveService.expensesBox).isEmpty, true);
    });

    test('byIncome() should filter correctly', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(expensesProvider.notifier);
      notifier.add(incomeId: 'inc-a', categoryId: 'c1', amount: 10.0);
      notifier.add(incomeId: 'inc-b', categoryId: 'c1', amount: 20.0);
      
      final resultA = notifier.byIncome('inc-a');
      expect(resultA, hasLength(1));
      expect(resultA[0].incomeId, 'inc-a');
    });
  });
}
