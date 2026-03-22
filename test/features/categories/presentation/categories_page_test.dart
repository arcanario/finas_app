import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:finas_app/features/categories/presentation/categories_page.dart';
import 'package:finas_app/features/categories/data/category_repository.dart';
import 'package:finas_app/features/settings/data/settings_repository.dart';
import 'package:finas_app/features/categories/domain/category.dart';
import 'package:finas_app/features/settings/domain/app_settings.dart';
import 'package:finas_app/core/storage/hive_service.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../expenses/presentation/test_utils.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('pt_BR', null);
  });

  setUp(() async {
    await initHiveForTest();
  });

  tearDown(() async {
    await Hive.deleteFromDisk();
  });

  final mockCategory = Category(
    id: 'cat-1',
    name: 'Alimentação',
    color: Colors.blue.value,
    createdAt: DateTime.now(),
  );

  testWidgets('CategoriesPage shows list of categories', (tester) async {
    await tester.pumpWidget(
      createTestWidget(
        child: const CategoriesPage(),
        overrides: [
          categoriesProvider.overrideWith(() => MockCategoriesNotifier([mockCategory])),
          settingsProvider.overrideWith(() => MockSettingsNotifier(AppSettings.defaults())),
        ],
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Alimentação'), findsWidgets);
    expect(find.text('Nova categoria'), findsOneWidget);
  });

  testWidgets('CategoriesPage allows adding a new category', (tester) async {
    await tester.pumpWidget(
      createTestWidget(
        child: const CategoriesPage(),
        overrides: [
          settingsProvider.overrideWith(() => MockSettingsNotifier(AppSettings.defaults())),
        ],
      ),
    );

    await tester.pumpAndSettle();

    final textField = find.widgetWithText(TextField, 'Nome da categoria');
    await tester.enterText(textField, 'Transporte');
    
    // Select a color (first one in the wrap)
    await tester.tap(find.byType(ChoiceChip).first);
    await tester.pump();
    
    await tester.tap(find.text('Salvar categoria'));
    await tester.pumpAndSettle();

    expect(find.text('Transporte'), findsOneWidget);
    expect(find.text('Categoria criada.'), findsOneWidget);
  });

  testWidgets('CategoriesPage opens edit modal and updates category', (tester) async {
    await tester.pumpWidget(
      createTestWidget(
        child: const CategoriesPage(),
        overrides: [
          // Use real notifier with initial data in Hive
          settingsProvider.overrideWith(() => MockSettingsNotifier(AppSettings.defaults())),
        ],
      ),
    );

    await tester.pumpAndSettle();

    // The real notifier has "Alimentação" by default
    expect(find.text('Alimentação'), findsWidgets);

    // Tap on the edit icon for Alimentação
    final editButton = find.descendant(
      of: find.ancestor(of: find.text('Alimentação'), matching: find.byType(Card)),
      matching: find.byIcon(Icons.edit_outlined),
    ).first;
    
    await tester.tap(editButton);
    await tester.pumpAndSettle();

    expect(find.text('Editar categoria'), findsOneWidget);
    
    final nameField = find.widgetWithText(TextField, 'Nome');
    await tester.enterText(nameField, 'Alimentação Editada');
    
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();

    expect(find.text('Alimentação Editada'), findsOneWidget);
  });

  testWidgets('CategoriesPage deletes category when not in use', (tester) async {
    await tester.pumpWidget(
      createTestWidget(
        child: const CategoriesPage(),
        overrides: [
          settingsProvider.overrideWith(() => MockSettingsNotifier(AppSettings.defaults())),
        ],
      ),
    );

    await tester.pumpAndSettle();
    
    expect(find.text('Alimentação'), findsWidgets);

    final deleteButton = find.descendant(
      of: find.ancestor(of: find.text('Alimentação'), matching: find.byType(Card)),
      matching: find.byIcon(Icons.delete_outline),
    ).first;
    
    await tester.tap(deleteButton);
    await tester.pumpAndSettle();

    expect(find.text('Alimentação'), findsNothing);
  });

  testWidgets('CategoriesPage prevents deletion when in use', (tester) async {
    // We need to use real notifier and put data in Hive
    final box = HiveService.box(HiveService.categoriesBox);
    final cat = Category(
      id: 'used-cat',
      name: 'In Use',
      color: Colors.red.value,
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
    );
    await box.put(cat.id, cat.toMap());

    final expensesBox = HiveService.box(HiveService.expensesBox);
    await expensesBox.put('exp-1', {
      'id': 'exp-1',
      'categoryId': 'used-cat',
      'amount': 100.0,
      'name': 'Lunch',
    });

    await tester.pumpWidget(
      createTestWidget(
        child: const CategoriesPage(),
        overrides: [
          settingsProvider.overrideWith(() => MockSettingsNotifier(AppSettings.defaults())),
        ],
      ),
    );

    await tester.pumpAndSettle();
    
    expect(find.text('In Use'), findsOneWidget);

    final deleteButton = find.descendant(
      of: find.ancestor(of: find.text('In Use'), matching: find.byType(Card)),
      matching: find.byIcon(Icons.delete_outline),
    );
    
    await tester.tap(deleteButton);
    await tester.pumpAndSettle();

    // Should still be there
    expect(find.text('In Use'), findsOneWidget);
    expect(find.textContaining('Não é possível deletar'), findsOneWidget);
  });
}
