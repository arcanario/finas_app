import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:finas_app/features/expenses/presentation/add_expense_page.dart';
import 'package:finas_app/features/expenses/data/expense_repository.dart';
import 'package:finas_app/features/incomes/data/income_repository.dart';
import 'package:finas_app/features/categories/data/category_repository.dart';
import 'package:finas_app/features/settings/data/settings_repository.dart';
import 'package:finas_app/features/establishments/data/establishment_repository.dart';
import 'package:finas_app/features/keywords/data/keyword_repository.dart';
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
    note: 'Teste nota',
  );

  testWidgets('showEditExpenseModal pre-fills data and allows editing', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      createTestWidget(
        child: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () => showEditExpenseModal(
              context: context,
              expense: mockExpense,
              incomes: [mockIncome],
              categories: [mockCategory],
              establishments: [],
              keywords: [],
              currencySymbol: 'R\$',
            ),
            child: const Text('Abrir Modal'),
          ),
        ),
        overrides: [
          incomesProvider.overrideWith(() => MockIncomesNotifier([mockIncome])),
          categoriesProvider.overrideWith(() => MockCategoriesNotifier([mockCategory])),
          expensesProvider.overrideWith(() => MockExpensesNotifier([mockExpense])),
          settingsProvider.overrideWith(() => MockSettingsNotifier(AppSettings.defaults())),
          establishmentsProvider.overrideWith(() => MockEstablishmentsNotifier([])),
          keywordsProvider.overrideWith(() => MockKeywordsNotifier([])),
        ],
      ),
    );

    await tester.tap(find.text('Abrir Modal'));
    await tester.pumpAndSettle();

    expect(find.text('Editar gasto'), findsOneWidget);
    expect(find.text('50.00'), findsOneWidget);
    expect(find.text('Teste nota'), findsOneWidget);

    // Edit amount
    await tester.enterText(find.widgetWithText(TextField, 'Valor'), '75.00');
    
    // Save
    await tester.tap(find.text('Salvar alterações'));
    await tester.pumpAndSettle();

    expect(find.text('Editar gasto'), findsNothing);
  });

  testWidgets('showEditExpenseModal allows deletion', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    bool deleted = false;

    await tester.pumpWidget(
      createTestWidget(
        child: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () => showEditExpenseModal(
              context: context,
              expense: mockExpense,
              incomes: [mockIncome],
              categories: [mockCategory],
              establishments: [],
              keywords: [],
              currencySymbol: 'R\$',
              onDelete: () => deleted = true,
            ),
            child: const Text('Abrir Modal'),
          ),
        ),
        overrides: [
          incomesProvider.overrideWith(() => MockIncomesNotifier([mockIncome])),
          categoriesProvider.overrideWith(() => MockCategoriesNotifier([mockCategory])),
          expensesProvider.overrideWith(() => MockExpensesNotifier([mockExpense])),
          settingsProvider.overrideWith(() => MockSettingsNotifier(AppSettings.defaults())),
          establishmentsProvider.overrideWith(() => MockEstablishmentsNotifier([])),
          keywordsProvider.overrideWith(() => MockKeywordsNotifier([])),
        ],
      ),
    );

    await tester.tap(find.text('Abrir Modal'));
    await tester.pumpAndSettle();

    final deleteButton = find.text('Excluir gasto');
    await tester.ensureVisible(deleteButton);
    await tester.tap(deleteButton);
    await tester.pumpAndSettle();

    // Confirm dialog
    expect(find.text('Tem certeza que deseja excluir este gasto?'), findsOneWidget);
    await tester.tap(find.text('Excluir'));
    await tester.pumpAndSettle();

    expect(deleted, isTrue);
    expect(find.text('Editar gasto'), findsNothing);
  });
}
