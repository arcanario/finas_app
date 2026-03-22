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
    incomes,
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
  final normalizedDate = DateTime(date.year, date.month, date.day);
  final resetThisMonth = _resetDateForMonth(income, normalizedDate.year, normalizedDate.month);

  if (!normalizedDate.isBefore(resetThisMonth)) {
    final nextMonth = DateTime(normalizedDate.year, normalizedDate.month + 1, 1);
    final nextReset = _resetDateForMonth(income, nextMonth.year, nextMonth.month);
    // Period ends at the very last millisecond of the day BEFORE the next reset.
    final periodEnd = DateTime(nextReset.year, nextReset.month, nextReset.day)
        .subtract(const Duration(milliseconds: 1));
    
    return DashboardPeriod(
      start: resetThisMonth,
      end: periodEnd,
    );
  }
  
  final prevMonth = DateTime(normalizedDate.year, normalizedDate.month - 1, 1);
  final prevReset = _resetDateForMonth(income, prevMonth.year, prevMonth.month);
  final periodEnd = DateTime(resetThisMonth.year, resetThisMonth.month, resetThisMonth.day)
      .subtract(const Duration(milliseconds: 1));

  return DashboardPeriod(
    start: prevReset,
    end: periodEnd,
  );
}

DashboardPeriod incomePeriodFromStart(Income income, DateTime start) {
  // Normalize start to beginning of day
  final normalizedStart = DateTime(start.year, start.month, start.day);
  final nextMonth = DateTime(normalizedStart.year, normalizedStart.month + 1, 1);
  final nextReset = _resetDateForMonth(income, nextMonth.year, nextMonth.month);
  
  return DashboardPeriod(
    start: normalizedStart,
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
