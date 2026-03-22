import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/storage/hive_service.dart';
import '../../incomes/domain/income.dart';
import '../domain/expense.dart';

final expensesProvider =
    NotifierProvider<ExpensesNotifier, List<Expense>>(ExpensesNotifier.new);

class ExpensesNotifier extends Notifier<List<Expense>> {
  final _uuid = const Uuid();

  @override
  List<Expense> build() {
    final box = HiveService.box(HiveService.expensesBox);
    final items =
        box.values.map((data) => Expense.fromMap(data)).toList(growable: false);
    return items..sort((a, b) => b.date.compareTo(a.date));
  }

  void add({
    required String incomeId,
    required String categoryId,
    required double amount,
    String? establishmentId,
    List<String> keywordIds = const [],
    String? note,
    DateTime? date,
    bool isRecurring = false,
    bool useIncomeDateForRecurrence = false,
  }) {
    final expense = Expense(
      id: _uuid.v4(),
      incomeId: incomeId,
      categoryId: categoryId,
      establishmentId: establishmentId,
      keywordIds: keywordIds,
      amount: amount,
      date: date ?? DateTime.now(),
      note: note,
      isRecurring: isRecurring,
      useIncomeDateForRecurrence: useIncomeDateForRecurrence,
    );
    HiveService.box(HiveService.expensesBox).put(expense.id, expense.toMap());
    state = [expense, ...state];
  }

  void remove(String id) {
    HiveService.box(HiveService.expensesBox).delete(id);
    state = state.where((item) => item.id != id).toList(growable: false);
  }

  void update(Expense expense) {
    HiveService.box(HiveService.expensesBox).put(expense.id, expense.toMap());
    state = [
      for (final item in state)
        if (item.id == expense.id) expense else item
    ]..sort((a, b) => b.date.compareTo(a.date));
  }

  List<Expense> byIncome(String incomeId) {
    return state
        .where((item) => item.incomeId == incomeId)
        .toList(growable: false);
  }
}

List<Expense> expandRecurringExpenses(
  List<Expense> expenses,
  DateTime start,
  DateTime end,
  List<Income> incomes,
) {
  if (expenses.isEmpty) return const [];
  final results = <Expense>[];
  final startMonth = DateTime(start.year, start.month);
  final endMonth = DateTime(end.year, end.month);
  for (final expense in expenses) {
    if (!expense.isRecurring) {
      if (!_isBefore(expense.date, start) && !_isAfter(expense.date, end)) {
        results.add(expense);
      }
      continue;
    }

    final income = incomes.firstWhere(
      (i) => i.id == expense.incomeId,
      orElse: () => incomes.first,
    );

    final first = DateTime(expense.date.year, expense.date.month, expense.date.day);
    if (_isAfter(first, end)) continue;
    var cursor = DateTime(first.year, first.month);
    if (_isAfter(startMonth, cursor)) {
      cursor = startMonth;
    }
    while (!_isAfter(cursor, endMonth)) {
      final day = expense.useIncomeDateForRecurrence
          ? income.resetDayForMonth(cursor)
          : _safeDay(expense.date.day, cursor.year, cursor.month);

      final occurrence = DateTime(cursor.year, cursor.month, day);
      if (!_isBefore(occurrence, first) &&
          !_isBefore(occurrence, start) &&
          !_isAfter(occurrence, end)) {
        results.add(
          expense.copyWith(
            id: '${expense.id}|${occurrence.toIso8601String()}',
            date: occurrence,
          ),
        );
      }
      cursor = DateTime(cursor.year, cursor.month + 1);
    }
  }
  return results..sort((a, b) => b.date.compareTo(a.date));
}

bool _isBefore(DateTime a, DateTime b) {
  return a.isBefore(b);
}

bool _isAfter(DateTime a, DateTime b) {
  return a.isAfter(b);
}

int _safeDay(int day, int year, int month) {
  final lastDay = DateTime(year, month + 1, 0).day;
  return day.clamp(1, lastDay);
}
