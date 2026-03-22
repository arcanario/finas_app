import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/utils/formatters.dart';
import '../../categories/data/category_repository.dart';
import '../../categories/domain/category.dart';
import '../../establishments/data/establishment_repository.dart';
import '../../expenses/data/expense_repository.dart';
import '../../incomes/data/income_repository.dart';
import '../../incomes/domain/income.dart';
import '../../keywords/data/keyword_repository.dart';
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
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.account_balance_wallet_outlined, size: 64),
                const SizedBox(height: 16),
                const Text('Cadastre uma renda primeiro.'),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => context.push('/expense/add'),
                    icon: const Icon(Icons.add, size: 32),
                    label: const Text('Adicionar gasto'),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      textStyle: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final expensesList = expenses.toList(growable: false)
      ..sort((a, b) => b.date.compareTo(a.date));

    final recentExpenses = expensesList.take(10).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gastos'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: SizedBox(
              width: double.infinity,
              child: FilledButton.tonalIcon(
                onPressed: () => context.push('/expense/add'),
                icon: const Icon(Icons.add, size: 40),
                label: const Text('Adicionar gasto'),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  textStyle: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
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
                        return const ExpenseFiltersPage(
                          initialIncomeId: null,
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
                      '${Formatters.dayLabel(expense.date)} · ${category?.name ?? 'Sem categoria'}',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit_outlined),
                          onPressed: () async {
                            final updated = await showEditExpenseModal(
                              context: context,
                              expense: expense,
                              incomes: incomes,
                              categories: categories,
                              establishments: ref.read(establishmentsProvider),
                              keywords: ref.read(keywordsProvider),
                              currencySymbol: settings.currencySymbol,
                              onDelete: () {
                                final originalId = expense.id.split('|').first;
                                ref
                                    .read(expensesProvider.notifier)
                                    .remove(originalId);
                              },
                            );
                            if (updated != null) {
                              final originalId = expense.id.split('|').first;
                              ref
                                  .read(expensesProvider.notifier)
                                  .update(updated.copyWith(id: originalId));
                            }
                          },
                          tooltip: 'Editar gasto',
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () async {
                            final isRecurring = expense.isRecurring;
                            final confirm = await showDialog<bool>(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: Text(isRecurring
                                    ? 'Excluir gasto recorrente'
                                    : 'Excluir gasto'),
                                content: Text(isRecurring
                                    ? 'Este é um gasto recorrente. Ao excluir, todas as ocorrências deste gasto (passadas e futuras) serão removidas permanentemente. Deseja continuar?'
                                    : 'Tem certeza que deseja excluir este gasto?'),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.of(context).pop(false),
                                    child: const Text('Cancelar'),
                                  ),
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.of(context).pop(true),
                                    style: TextButton.styleFrom(
                                      foregroundColor:
                                          Theme.of(context).colorScheme.error,
                                    ),
                                    child: const Text('Excluir'),
                                  ),
                                ],
                              ),
                            );

                            if (confirm == true) {
                              final originalId = expense.id.split('|').first;
                              ref
                                  .read(expensesProvider.notifier)
                                  .remove(originalId);
                            }
                          },
                          tooltip: 'Excluir gasto',
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}
