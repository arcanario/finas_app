import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';

import '../../../core/utils/formatters.dart';
import '../../categories/data/category_repository.dart';
import '../../categories/domain/category.dart';
import '../../expenses/data/expense_repository.dart';
import '../../incomes/data/income_repository.dart';
import '../../settings/data/settings_repository.dart';

class ExpensesPage extends ConsumerStatefulWidget {
  const ExpensesPage({super.key});

  @override
  ConsumerState<ExpensesPage> createState() => _ExpensesPageState();
}

class _ExpensesPageState extends ConsumerState<ExpensesPage> {
  static const _emptyLottieUrl =
      'https://assets9.lottiefiles.com/packages/lf20_jcikwtux.json';

  @override
  Widget build(BuildContext context) {
    final incomes = ref.watch(incomesProvider);
    final categories = ref.watch(categoriesProvider);
    final expenses = ref.watch(expensesProvider);
    final settings = ref.watch(settingsProvider);

    if (incomes.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Gastos'),
          actions: [
            FilledButton.icon(
              onPressed: () => context.push('/expense'),
              icon: const Icon(Icons.add, size: 24),
              label: const Text('Adicionar gasto'),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              ),
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: 160,
                  child: Lottie.network(_emptyLottieUrl, fit: BoxFit.contain),
                ),
                const SizedBox(height: 12),
                const Text('Cadastre uma renda primeiro.'),
              ],
            ),
          ),
        ),
      );
    }

    final selectedIncomeId = settings.selectedIncomeId ?? incomes.first.id;

    final incomeExpenses = expenses
        .where((expense) => expense.incomeId == selectedIncomeId)
        .toList(growable: false)
      ..sort((a, b) => b.date.compareTo(a.date));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gastos'),
        actions: [
          FilledButton.icon(
            onPressed: () => context.push('/expense'),
            icon: const Icon(Icons.add, size: 24),
            label: const Text('Adicionar gasto'),
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Seus gastos',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          if (incomeExpenses.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: 140,
                    child: Lottie.network(
                      _emptyLottieUrl,
                      fit: BoxFit.contain,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text('Nenhum gasto registrado.'),
                ],
              ),
            )
          else
            ...incomeExpenses.map(
              (expense) {
                Category? category;
                for (final item in categories) {
                  if (item.id == expense.categoryId) {
                    category = item;
                    break;
                  }
                }
                return Card(
                  child: ListTile(
                    title: Text(
                      Formatters.currency(
                        expense.amount,
                        symbol: settings.currencySymbol,
                      ),
                    ),
                    subtitle: Text(
                      '${Formatters.dayLabel(expense.date)} · ${category?.name ?? 'Categoria removida'}${expense.isRecurring ? ' · Recorrente' : ''}',
                    ),
                    trailing: expense.establishmentId != null
                        ? const Icon(Icons.storefront_outlined)
                        : null,
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}
