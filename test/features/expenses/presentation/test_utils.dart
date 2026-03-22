import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:finas_app/core/storage/hive_service.dart';
import 'package:finas_app/features/expenses/data/expense_repository.dart';
import 'package:finas_app/features/expenses/domain/expense.dart';
import 'package:finas_app/features/incomes/data/income_repository.dart';
import 'package:finas_app/features/incomes/domain/income.dart';
import 'package:finas_app/features/categories/data/category_repository.dart';
import 'package:finas_app/features/categories/domain/category.dart';
import 'package:finas_app/features/settings/data/settings_repository.dart';
import 'package:finas_app/features/settings/domain/app_settings.dart';
import 'package:finas_app/features/establishments/data/establishment_repository.dart';
import 'package:finas_app/features/establishments/domain/establishment.dart';
import 'package:finas_app/features/keywords/data/keyword_repository.dart';
import 'package:finas_app/features/keywords/domain/keyword.dart';
import 'package:finas_app/features/limits/data/limit_repository.dart';
import 'package:finas_app/features/limits/domain/limit.dart';

Future<void> initHiveForTest() async {
  final tempDir = await Directory.systemTemp.createTemp();
  Hive.init(tempDir.path);
  await Future.wait([
    Hive.openBox<Map>(HiveService.incomesBox),
    Hive.openBox<Map>(HiveService.expensesBox),
    Hive.openBox<Map>(HiveService.categoriesBox),
    Hive.openBox<Map>(HiveService.establishmentsBox),
    Hive.openBox<Map>(HiveService.limitsBox),
    Hive.openBox<Map>(HiveService.keywordsBox),
    Hive.openBox<Map>(HiveService.settingsBox),
  ]);
}

class MockIncomesNotifier extends IncomesNotifier {
  MockIncomesNotifier(this.initialState);
  final List<Income> initialState;
  @override
  List<Income> build() => initialState;

  @override
  Income add({
    required String name,
    required double amount,
    required int resetDay,
    String resetRule = 'custom',
  }) {
    return Income(
      id: 'mock-inc-id',
      name: name,
      amount: amount,
      resetDay: resetDay,
      resetRule: resetRule,
      createdAt: DateTime.now(),
      amountHistory: [],
      resetDayHistory: [],
    );
  }

  @override
  void update(Income income) {
    // No-op
  }

  @override
  void remove(String id) {
    // No-op
  }
}

class MockCategoriesNotifier extends CategoriesNotifier {
  MockCategoriesNotifier(this.initialState);
  final List<Category> initialState;
  @override
  List<Category> build() => initialState;

  @override
  Category add({required String name, required Color color}) {
    return Category(
      id: 'mock-id',
      name: name,
      color: color.value,
      createdAt: DateTime.now(),
    );
  }

  @override
  void update(Category category) {
    // No-op
  }

  @override
  void remove(String id) {
    // No-op
  }
}

class MockExpensesNotifier extends ExpensesNotifier {
  MockExpensesNotifier(this.initialState);
  final List<Expense> initialState;
  @override
  List<Expense> build() => initialState;

  @override
  void update(Expense expense) {
    // No-op
  }

  @override
  void remove(String id) {
    // No-op
  }
}

class MockSettingsNotifier extends SettingsNotifier {
  MockSettingsNotifier(this.initialState);
  final AppSettings initialState;
  @override
  AppSettings build() => initialState;
}

class MockEstablishmentsNotifier extends EstablishmentsNotifier {
  MockEstablishmentsNotifier(this.initialState);
  final List<Establishment> initialState;
  @override
  List<Establishment> build() => initialState;

  @override
  Establishment add({
    required String name,
    required String categoryId,
    List<String> keywordIds = const [],
  }) {
    return Establishment(
      id: 'mock-est-id',
      name: name,
      categoryId: categoryId,
      createdAt: DateTime.now(),
      keywordIds: keywordIds,
    );
  }

  @override
  void update(Establishment establishment) {
    // No-op
  }

  @override
  void remove(String id) {
    // No-op
  }
}

class MockKeywordsNotifier extends KeywordsNotifier {
  MockKeywordsNotifier(this.initialState);
  final List<Keyword> initialState;
  @override
  List<Keyword> build() => initialState;

  @override
  Keyword add(String name) {
    return Keyword(
      id: 'mock-kw-id',
      name: name,
      createdAt: DateTime.now(),
    );
  }

  @override
  void update(Keyword keyword) {
    // No-op
  }

  @override
  void remove(String id) {
    // No-op
  }
}

class MockLimitsNotifier extends LimitsNotifier {
  MockLimitsNotifier(this.initialState);
  final List<Limit> initialState;
  @override
  List<Limit> build() => initialState;

  @override
  void add({
    required String incomeId,
    required double amount,
    required String period,
    String? categoryId,
    required int color,
    required bool isRecurring,
    required DateTime startAt,
    bool isActive = true,
    required bool resetOnIncomeDate,
    int? resetDay,
    int? resetWeekday,
    int? intervalDays,
  }) {
    // No-op for tests unless we want to verify state changes
  }

  @override
  void update(Limit limit) {
    // No-op
  }

  @override
  void remove(String id) {
    // No-op
  }
}

class MockGoRouter extends InheritedWidget {
  const MockGoRouter({
    super.key,
    required super.child,
    required this.goRouter,
  });

  final GoRouter goRouter;

  static MockGoRouter? of(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<MockGoRouter>();
  }

  @override
  bool updateShouldNotify(MockGoRouter oldWidget) => goRouter != oldWidget.goRouter;
}

// Simple wrapper for testing with Riverpod and basic MaterialApp
Widget createTestWidget({
  required Widget child,
  List<Override> overrides = const [],
}) {
  return ProviderScope(
    overrides: overrides,
    child: MaterialApp(
      home: child,
    ),
  );
}

// Wrapper with Mock Router
Widget createTestWidgetWithRouter({
  required Widget child,
  required GoRouter router,
  List<Override> overrides = const [],
}) {
  return ProviderScope(
    overrides: overrides,
    child: MaterialApp.router(
      routerConfig: router,
    ),
  );
}
