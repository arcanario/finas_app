import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:finas_app/features/limits/presentation/edit_limit_page.dart';
import 'package:finas_app/features/limits/data/limit_repository.dart';
import 'package:finas_app/features/incomes/data/income_repository.dart';
import 'package:finas_app/features/categories/data/category_repository.dart';
import 'package:finas_app/features/settings/data/settings_repository.dart';
import 'package:finas_app/features/incomes/domain/income.dart';
import 'package:finas_app/features/categories/domain/category.dart';
import 'package:finas_app/features/limits/domain/limit.dart';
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

  final mockLimit = Limit(
    id: 'lim-1',
    incomeId: 'income-1',
    categoryId: 'cat-1',
    amount: 1000.0,
    period: 'Mensal',
    color: Colors.blue.value,
    isRecurring: true,
    isActive: true,
    startAt: DateTime.now(),
    resetOnIncomeDate: true,
    resetDay: 1,
    resetWeekday: 1,
    intervalDays: 30,
    createdAt: DateTime.now(),
  );

  testWidgets('EditLimitPage pre-fills data correctly', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      createTestWidget(
        child: EditLimitPage(limitId: mockLimit.id),
        overrides: [
          incomesProvider.overrideWith(() => MockIncomesNotifier([mockIncome])),
          categoriesProvider.overrideWith(() => MockCategoriesNotifier([mockCategory])),
          limitsProvider.overrideWith(() => MockLimitsNotifier([mockLimit])),
          settingsProvider.overrideWith(() => MockSettingsNotifier(AppSettings.defaults())),
        ],
      ),
    );

    await tester.pumpAndSettle();

    // Check pre-filled amount (it's formatted with toStringAsFixed(2))
    expect(find.text('1000.00'), findsOneWidget);
    // Check pre-filled income name
    expect(find.text('Salário'), findsWidgets);
    // Check pre-filled category
    expect(find.text('Alimentação'), findsWidgets);
  });

  testWidgets('EditLimitPage validates edited amount', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      createTestWidget(
        child: EditLimitPage(limitId: mockLimit.id),
        overrides: [
          incomesProvider.overrideWith(() => MockIncomesNotifier([mockIncome])),
          categoriesProvider.overrideWith(() => MockCategoriesNotifier([mockCategory])),
          limitsProvider.overrideWith(() => MockLimitsNotifier([mockLimit])),
          settingsProvider.overrideWith(() => MockSettingsNotifier(AppSettings.defaults())),
        ],
      ),
    );

    await tester.pumpAndSettle();

    // Clear amount and try to save
    await tester.enterText(find.byType(TextFormField).first, '');
    await tester.tap(find.text('Salvar alterações'));
    await tester.pumpAndSettle();

    expect(find.text('Informe o valor'), findsOneWidget);
  });

  testWidgets('EditLimitPage allows deleting limit', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      createTestWidget(
        child: EditLimitPage(limitId: mockLimit.id),
        overrides: [
          incomesProvider.overrideWith(() => MockIncomesNotifier([mockIncome])),
          categoriesProvider.overrideWith(() => MockCategoriesNotifier([mockCategory])),
          limitsProvider.overrideWith(() => MockLimitsNotifier([mockLimit])),
          settingsProvider.overrideWith(() => MockSettingsNotifier(AppSettings.defaults())),
        ],
      ),
    );

    await tester.pumpAndSettle();

    final deleteButton = find.text('Excluir limite');
    await tester.ensureVisible(deleteButton);
    await tester.tap(deleteButton);
    await tester.pumpAndSettle();

    // In a real scenario, it would pop. We just check if it didn't crash.
  });
}
