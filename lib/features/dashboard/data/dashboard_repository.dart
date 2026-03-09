import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../expenses/data/expense_repository.dart';
import '../../incomes/data/income_repository.dart';
import '../../incomes/domain/income.dart';
import '../../settings/data/settings_repository.dart';
import '../domain/dashboard_summary.dart';

final dashboardPeriodProvider = StateProvider<DateTime>((ref) {
  return DateTime.now();
});

final dashboardSummaryProvider = Provider<DashboardSummary?>((ref) {
  final incomes = ref.watch(incomesProvider);
  final expenses = ref.watch(expensesProvider);
  final settings = ref.watch(settingsProvider);
  final anchorDate = ref.watch(dashboardPeriodProvider);

  if (incomes.isEmpty) return null;
  final selectedIncome = incomes.firstWhere(
    (income) => income.id == settings.selectedIncomeId,
    orElse: () => incomes.first,
  );
  final period = incomePeriodForDate(selectedIncome, anchorDate);
  final totalExpenses = expandRecurringExpenses(
    expenses.where((expense) => expense.incomeId == selectedIncome.id).toList(),
    period.start,
    period.end,
  ).fold<double>(0, (sum, item) => sum + item.amount);
  final effectiveAmount = selectedIncome.amountForMonth(period.start);
  return DashboardSummary(
    income: selectedIncome,
    totalExpenses: totalExpenses,
    balance: effectiveAmount - totalExpenses,
  );
});

class DashboardPeriod {
  const DashboardPeriod({
    required this.start,
    required this.end,
  });

  final DateTime start;
  final DateTime end;

  bool contains(DateTime date) {
    return !date.isBefore(start) && !date.isAfter(end);
  }
}

DashboardPeriod incomePeriodForDate(Income income, DateTime date) {
  final resetThisMonth = _resetDateForMonth(income, date.year, date.month);
  if (!date.isBefore(resetThisMonth)) {
    final nextMonth = DateTime(date.year, date.month + 1, 1);
    final nextReset =
        _resetDateForMonth(income, nextMonth.year, nextMonth.month);
    return DashboardPeriod(
      start: resetThisMonth,
      end: _endOfDay(nextReset.subtract(const Duration(days: 1))),
    );
  }
  final prevMonth = DateTime(date.year, date.month - 1, 1);
  final prevReset = _resetDateForMonth(income, prevMonth.year, prevMonth.month);
  return DashboardPeriod(
    start: prevReset,
    end: _endOfDay(resetThisMonth.subtract(const Duration(days: 1))),
  );
}

DashboardPeriod incomePeriodFromStart(Income income, DateTime start) {
  final nextMonth = DateTime(start.year, start.month + 1, 1);
  final nextReset =
      _resetDateForMonth(income, nextMonth.year, nextMonth.month);
  return DashboardPeriod(
    start: DateTime(start.year, start.month, start.day),
    end: _endOfDay(nextReset.subtract(const Duration(days: 1))),
  );
}

DateTime previousIncomePeriodStart(Income income, DateTime currentStart) {
  final previousAnchor = currentStart.subtract(const Duration(days: 1));
  return incomePeriodForDate(income, previousAnchor).start;
}

DateTime nextIncomePeriodStart(Income income, DateTime currentStart) {
  final nextMonth = DateTime(currentStart.year, currentStart.month + 1, 1);
  return _resetDateForMonth(income, nextMonth.year, nextMonth.month);
}

DateTime _resetDateForMonth(Income income, int year, int month) {
  final resetDay = income.resetDayForMonth(DateTime(year, month));
  final lastDayOfMonth = DateTime(year, month + 1, 0).day;
  final safeDay = resetDay.clamp(1, lastDayOfMonth);
  return DateTime(year, month, safeDay);
}

DateTime _endOfDay(DateTime date) {
  return DateTime(date.year, date.month, date.day, 23, 59, 59, 999);
}
