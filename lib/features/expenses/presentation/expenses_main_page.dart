import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/utils/formatters.dart';
import '../../categories/data/category_repository.dart';
import '../../categories/domain/category.dart';
import '../../expenses/data/expense_repository.dart';
import '../../incomes/data/income_repository.dart';
import '../../settings/data/settings_repository.dart';
import 'add_expense_page.dart';

class ExpensesMainPage extends ConsumerStatefulWidget {
  const ExpensesMainPage({super.key});

  @override
  ConsumerState<ExpensesMainPage> createState() => _ExpensesMainPageState();
}

class _ExpensesMainPageState extends ConsumerState<ExpensesMainPage> {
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
              onPressed: () => context.push('/expense/add'),
              icon: const Icon(Icons.add, size: 24),
              label: const Text('Adicionar gasto'),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              ),
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text('Cadastre uma renda primeiro.'),
          ),
        ),
      );
    }

    final selectedIncomeId = settings.selectedIncomeId ?? incomes.first.id;

    final incomeExpenses = expenses
        .where((expense) => expense.incomeId == selectedIncomeId)
        .toList(growable: false)
      ..sort((a, b) => b.date.compareTo(a.date));

    final recentExpenses = incomeExpenses.take(10).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gastos'),
        actions: [
          FilledButton.icon(
            onPressed: () => context.push('/expense/add'),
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
          Row(
            children: [
              Expanded(
                child: Text(
                  'Gastos adicionados',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              TextButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) {
                        // Import ExpenseFiltersPage from add_expense_page.dart
                        return ExpenseFiltersPage(
                          initialIncomeId: selectedIncomeId,
                        );
                      },
                    ),
                  );
                },
                child: const Text('Ver mais'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (recentExpenses.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Text('Nenhum gasto registrado ainda.'),
            )
          else
            ...recentExpenses.map(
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
