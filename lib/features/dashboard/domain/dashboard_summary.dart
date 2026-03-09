import '../../incomes/domain/income.dart';

class DashboardSummary {
  const DashboardSummary({
    required this.income,
    required this.totalExpenses,
    required this.balance,
  });

  final Income income;
  final double totalExpenses;
  final double balance;
}
