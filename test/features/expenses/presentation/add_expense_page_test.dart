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

  testWidgets('AddExpensePage shows form and validates amount', (tester) async {
    // Set a larger screen size to avoid lazy loading issues
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      createTestWidget(
        child: const AddExpensePage(),
        overrides: [
          incomesProvider.overrideWith(() => MockIncomesNotifier([mockIncome])),
          categoriesProvider.overrideWith(() => MockCategoriesNotifier([mockCategory])),
          expensesProvider.overrideWith(() => MockExpensesNotifier([])),
          settingsProvider.overrideWith(() => MockSettingsNotifier(AppSettings.defaults())),
          establishmentsProvider.overrideWith(() => MockEstablishmentsNotifier([])),
          keywordsProvider.overrideWith(() => MockKeywordsNotifier([])),
        ],
      ),
    );

    await tester.pumpAndSettle();

    // Verify if the "empty state" message is NOT showing
    expect(find.text('Cadastre ao menos uma renda e categoria.'), findsNothing);

    expect(find.text('Valor'), findsOneWidget);
    expect(find.text('Renda'), findsOneWidget);
    expect(find.text('Categoria'), findsOneWidget);

    // Try to save without amount
    final saveButton = find.text('Salvar gasto');
    expect(saveButton, findsOneWidget);
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    expect(find.text('Informe o valor'), findsOneWidget);
  });

  testWidgets('AddExpensePage allows selecting category', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      createTestWidget(
        child: const AddExpensePage(),
        overrides: [
          incomesProvider.overrideWith(() => MockIncomesNotifier([mockIncome])),
          categoriesProvider.overrideWith(() => MockCategoriesNotifier([mockCategory])),
          expensesProvider.overrideWith(() => MockExpensesNotifier([])),
          settingsProvider.overrideWith(() => MockSettingsNotifier(AppSettings.defaults())),
          establishmentsProvider.overrideWith(() => MockEstablishmentsNotifier([])),
          keywordsProvider.overrideWith(() => MockKeywordsNotifier([])),
        ],
      ),
    );

    await tester.pumpAndSettle();

    // Select category dropdown
    await tester.tap(find.text('Selecione')); 
    await tester.pumpAndSettle();
    
    // Select the category from dropdown
    await tester.tap(find.text('Alimentação').last);
    await tester.pumpAndSettle();

    expect(find.text('Alimentação'), findsWidgets);
  });

  testWidgets('AddExpensePage toggles recurring switch', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      createTestWidget(
        child: const AddExpensePage(),
        overrides: [
          incomesProvider.overrideWith(() => MockIncomesNotifier([mockIncome])),
          categoriesProvider.overrideWith(() => MockCategoriesNotifier([mockCategory])),
          expensesProvider.overrideWith(() => MockExpensesNotifier([])),
          settingsProvider.overrideWith(() => MockSettingsNotifier(AppSettings.defaults())),
          establishmentsProvider.overrideWith(() => MockEstablishmentsNotifier([])),
          keywordsProvider.overrideWith(() => MockKeywordsNotifier([])),
        ],
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Usar data da renda para recorrência'), findsNothing);

    await tester.tap(find.byType(SwitchListTile).first);
    await tester.pumpAndSettle();

    expect(find.text('Usar data da renda para recorrência'), findsOneWidget);
  });
}
