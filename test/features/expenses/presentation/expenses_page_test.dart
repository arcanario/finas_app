import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:finas_app/features/expenses/presentation/expenses_page.dart';
import 'package:finas_app/features/expenses/data/expense_repository.dart';
import 'package:finas_app/features/incomes/data/income_repository.dart';
import 'package:finas_app/features/categories/data/category_repository.dart';
import 'package:finas_app/features/settings/data/settings_repository.dart';
import 'package:finas_app/features/incomes/domain/income.dart';
import 'package:finas_app/features/categories/domain/category.dart';
import 'package:finas_app/features/expenses/domain/expense.dart';
import 'package:finas_app/features/settings/domain/app_settings.dart';
import 'test_utils.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('pt_BR', null);
  });

  final mockIncome = Income(
    id: 'income-1',
    name: 'Salário',
    amount: 5000,
    resetDay: 1,
    amountHistory: [],
    resetDayHistory: [],
    resetRule: 'custom',
    createdAt: DateTime.now(),
  );

  final mockCategory = Category(
    id: 'cat-1',
    name: 'Alimentação',
    color: Colors.blue.value,
    createdAt: DateTime.now(),
  );

  final mockExpense = Expense(
    id: 'exp-1',
    incomeId: 'income-1',
    categoryId: 'cat-1',
    amount: 50.0,
    date: DateTime.now(),
  );

  testWidgets('ExpensesPage shows message to register income when incomes is empty', (tester) async {
    // Wrap in runAsync to avoid timer issues with Lottie
    await tester.runAsync(() async {
      await tester.pumpWidget(
        createTestWidget(
          child: const ExpensesPage(),
          overrides: [
            incomesProvider.overrideWith(() => MockIncomesNotifier([])),
            categoriesProvider.overrideWith(() => MockCategoriesNotifier([])),
            expensesProvider.overrideWith(() => MockExpensesNotifier([])),
            settingsProvider.overrideWith(() => MockSettingsNotifier(AppSettings.defaults())),
          ],
        ),
      );
      await tester.pump();
    });

    expect(find.text('Cadastre uma renda primeiro.'), findsOneWidget);
    expect(find.text('Adicionar gasto'), findsOneWidget);
  });

  testWidgets('ExpensesPage shows empty state when no expenses but income exists', (tester) async {
    await tester.runAsync(() async {
      await tester.pumpWidget(
        createTestWidget(
          child: const ExpensesPage(),
          overrides: [
            incomesProvider.overrideWith(() => MockIncomesNotifier([mockIncome])),
            categoriesProvider.overrideWith(() => MockCategoriesNotifier([mockCategory])),
            expensesProvider.overrideWith(() => MockExpensesNotifier([])),
            settingsProvider.overrideWith(() => MockSettingsNotifier(AppSettings.defaults())),
          ],
        ),
      );
      await tester.pump();
    });

    expect(find.text('Nenhum gasto registrado.'), findsOneWidget);
    expect(find.text('Seus gastos'), findsOneWidget);
  });

  testWidgets('ExpensesPage shows list of expenses', (tester) async {
    await tester.runAsync(() async {
      await tester.pumpWidget(
        createTestWidget(
          child: const ExpensesPage(),
          overrides: [
            incomesProvider.overrideWith(() => MockIncomesNotifier([mockIncome])),
            categoriesProvider.overrideWith(() => MockCategoriesNotifier([mockCategory])),
            expensesProvider.overrideWith(() => MockExpensesNotifier([mockExpense])),
            settingsProvider.overrideWith(() => MockSettingsNotifier(AppSettings.defaults())),
          ],
        ),
      );
      await tester.pump();
    });

    expect(find.textContaining('50,00'), findsOneWidget);
    expect(find.textContaining('Alimentação'), findsOneWidget);
  });
}
