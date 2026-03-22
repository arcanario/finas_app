import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../dashboard/data/dashboard_repository.dart';
import '../../expenses/data/expense_repository.dart';
import '../../incomes/data/income_repository.dart';

class SplashPage extends ConsumerStatefulWidget {
  const SplashPage({super.key});

  @override
  ConsumerState<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends ConsumerState<SplashPage> {
  @override
  Widget build(BuildContext context) {
    final incomes = ref.watch(incomesProvider);
    final expenses = ref.watch(expensesProvider);
    final theme = Theme.of(context);
    final now = DateTime.now();

    double totalIncome = 0;
    double totalBalance = 0;

    for (final income in incomes) {
      final period = incomePeriodForDate(income, now);

      final incomeExpenses = expandRecurringExpenses(
        expenses.where((expense) => expense.incomeId == income.id).toList(),
        period.start,
        period.end,
        incomes,
      );

      final spent = incomeExpenses.fold<double>(
        0,
        (sum, item) => sum + item.amount,
      );

      final amount = income.amountForMonth(period.start);

      totalIncome += amount;
      totalBalance += (amount - spent);
    }

    final hasIncome = totalIncome > 0;
    final ratio = hasIncome ? totalBalance / totalIncome : 0.0;

    // oldMan só aparece se existir renda E saldo < 30%
    final showOldMan = hasIncome && ratio < 0.4;

    final imagePath = showOldMan
        ? 'assets/splash/oldMan.png'
        : 'assets/splash/richOldman.png';

    return PopScope(
      canPop: false,
      child: Scaffold(
        body: Container(
          width: double.infinity,
          height: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
          ),
          child: Column(
            children: [
              const Spacer(),
              Image.asset(
                imagePath,
                fit: BoxFit.contain,
                height: 300,
                errorBuilder: (context, error, stackTrace) {
                  return const SizedBox(
                    height: 300,
                    child: Center(
                      child: Icon(
                        Icons.account_balance_wallet_outlined,
                        size: 72,
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 24),
              Text(
                'Finas',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Organize suas finanças com clareza.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const Spacer(),
              const SizedBox(height: 16),
              SizedBox(
                width: 220,
                child: LinearProgressIndicator(
                  minHeight: 6,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}