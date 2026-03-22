import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:finas_app/features/limits/presentation/add_limit_page.dart';
import 'package:finas_app/features/limits/data/limit_repository.dart';
import 'package:finas_app/features/incomes/data/income_repository.dart';
import 'package:finas_app/features/categories/data/category_repository.dart';
import 'package:finas_app/features/settings/data/settings_repository.dart';
import 'package:finas_app/features/incomes/domain/income.dart';
import 'package:finas_app/features/categories/domain/category.dart';
import 'package:finas_app/features/settings/domain/app_settings.dart';
import '../../expenses/presentation/test_utils.dart';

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

  testWidgets('AddLimitPage shows form and validates amount', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      createTestWidget(
        child: const AddLimitPage(),
        overrides: [
          incomesProvider.overrideWith(() => MockIncomesNotifier([mockIncome])),
          categoriesProvider.overrideWith(() => MockCategoriesNotifier([mockCategory])),
          limitsProvider.overrideWith(() => MockLimitsNotifier([])),
          settingsProvider.overrideWith(() => MockSettingsNotifier(AppSettings.defaults())),
        ],
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Valor'), findsOneWidget);
    expect(find.text('Renda'), findsOneWidget);

    // Try to save without amount
    final saveButton = find.text('Salvar limite');
    await tester.ensureVisible(saveButton);
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    expect(find.text('Informe o valor'), findsOneWidget);
  });

  testWidgets('AddLimitPage allows selecting category', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      createTestWidget(
        child: const AddLimitPage(),
        overrides: [
          incomesProvider.overrideWith(() => MockIncomesNotifier([mockIncome])),
          categoriesProvider.overrideWith(() => MockCategoriesNotifier([mockCategory])),
          limitsProvider.overrideWith(() => MockLimitsNotifier([])),
          settingsProvider.overrideWith(() => MockSettingsNotifier(AppSettings.defaults())),
        ],
      ),
    );

    await tester.pumpAndSettle();

    // Select category dropdown (AppSelect)
    // For limits, it defaults to 'Limite geral'
    await tester.tap(find.text('Limite geral')); 
    await tester.pumpAndSettle();
    
    // Select the category from dropdown (GroupButton in centered modal)
    await tester.tap(find.text('Alimentação').last);
    await tester.pumpAndSettle();

    expect(find.text('Alimentação'), findsWidgets);
  });

  testWidgets('AddLimitPage toggles period and shows specific fields', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      createTestWidget(
        child: const AddLimitPage(),
        overrides: [
          incomesProvider.overrideWith(() => MockIncomesNotifier([mockIncome])),
          categoriesProvider.overrideWith(() => MockCategoriesNotifier([mockCategory])),
          limitsProvider.overrideWith(() => MockLimitsNotifier([])),
          settingsProvider.overrideWith(() => MockSettingsNotifier(AppSettings.defaults())),
        ],
      ),
    );

    await tester.pumpAndSettle();

    // Change to 'Semanal'
    await tester.tap(find.text('Mensal'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Semanal').last);
    await tester.pumpAndSettle();

    expect(find.text('Dia da semana para reset'), findsOneWidget);

    // Change to 'Personalizado'
    await tester.tap(find.text('Semanal'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Personalizado').last);
    await tester.pumpAndSettle();

    expect(find.text('Intervalo em dias'), findsOneWidget);
  });
}
