import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:finas_app/features/limits/presentation/limits_page.dart';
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

  testWidgets('LimitsPage shows message to register income when incomes is empty', (tester) async {
    await tester.runAsync(() async {
      await tester.pumpWidget(
        createTestWidget(
          child: const LimitsPage(),
          overrides: [
            incomesProvider.overrideWith(() => MockIncomesNotifier([])),
            categoriesProvider.overrideWith(() => MockCategoriesNotifier([])),
            limitsProvider.overrideWith(() => MockLimitsNotifier([])),
            settingsProvider.overrideWith(() => MockSettingsNotifier(AppSettings.defaults())),
          ],
        ),
      );
      await tester.pump();
    });

    expect(find.text('Cadastre uma renda primeiro.'), findsOneWidget);
    expect(find.text('Adicionar limite'), findsOneWidget);
  });

  testWidgets('LimitsPage shows empty state when no limits but income exists', (tester) async {
    await tester.runAsync(() async {
      await tester.pumpWidget(
        createTestWidget(
          child: const LimitsPage(),
          overrides: [
            incomesProvider.overrideWith(() => MockIncomesNotifier([mockIncome])),
            categoriesProvider.overrideWith(() => MockCategoriesNotifier([mockCategory])),
            limitsProvider.overrideWith(() => MockLimitsNotifier([])),
            settingsProvider.overrideWith(() => MockSettingsNotifier(AppSettings.defaults())),
          ],
        ),
      );
      await tester.pump();
    });

    expect(find.text('Nenhum limite configurado.'), findsOneWidget);
    expect(find.text('Seus limites'), findsOneWidget);
  });

  testWidgets('LimitsPage shows list of limits', (tester) async {
    await tester.runAsync(() async {
      await tester.pumpWidget(
        createTestWidget(
          child: const LimitsPage(),
          overrides: [
            incomesProvider.overrideWith(() => MockIncomesNotifier([mockIncome])),
            categoriesProvider.overrideWith(() => MockCategoriesNotifier([mockCategory])),
            limitsProvider.overrideWith(() => MockLimitsNotifier([mockLimit])),
            settingsProvider.overrideWith(() => MockSettingsNotifier(AppSettings.defaults())),
          ],
        ),
      );
      await tester.pump();
    });

    expect(find.textContaining('1.000,00'), findsOneWidget);
    expect(find.textContaining('Alimentação'), findsOneWidget);
    expect(find.textContaining('Mensal'), findsOneWidget);
  });
}
