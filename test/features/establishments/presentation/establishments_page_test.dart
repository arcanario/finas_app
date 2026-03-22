import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:finas_app/features/establishments/presentation/establishments_page.dart';
import 'package:finas_app/features/establishments/data/establishment_repository.dart';
import 'package:finas_app/features/categories/data/category_repository.dart';
import 'package:finas_app/features/keywords/data/keyword_repository.dart';
import 'package:finas_app/features/settings/data/settings_repository.dart';
import 'package:finas_app/features/establishments/domain/establishment.dart';
import 'package:finas_app/features/categories/domain/category.dart';
import 'package:finas_app/features/keywords/domain/keyword.dart';
import 'package:finas_app/features/settings/domain/app_settings.dart';
import '../../expenses/presentation/test_utils.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('pt_BR', null);
  });

  final mockCategory = Category(
    id: 'cat-1',
    name: 'Alimentação',
    color: Colors.blue.value,
    createdAt: DateTime.now(),
  );

  final mockEstablishment = Establishment(
    id: 'est-1',
    name: 'Supermercado Sol',
    categoryId: 'cat-1',
    createdAt: DateTime.now(),
    keywordIds: ['kw-1'],
  );

  final mockKeyword = Keyword(
    id: 'kw-1',
    name: 'Mercado',
    createdAt: DateTime.now(),
  );

  testWidgets('EstablishmentsPage shows list filtered by category', (tester) async {
    await tester.pumpWidget(
      createTestWidget(
        child: const EstablishmentsPage(),
        overrides: [
          categoriesProvider.overrideWith(() => MockCategoriesNotifier([mockCategory])),
          establishmentsProvider.overrideWith(() => MockEstablishmentsNotifier([mockEstablishment])),
          keywordsProvider.overrideWith(() => MockKeywordsNotifier([mockKeyword])),
          settingsProvider.overrideWith(() => MockSettingsNotifier(AppSettings.defaults())),
        ],
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Supermercado Sol'), findsOneWidget);
    // There are two "Mercado" (one in Chip, one in subtitle). We use textContaining and check for at least one.
    expect(find.textContaining('Mercado'), findsAtLeast(1));
  });

  testWidgets('EstablishmentsPage shows message when no category exists', (tester) async {
    await tester.pumpWidget(
      createTestWidget(
        child: const EstablishmentsPage(),
        overrides: [
          categoriesProvider.overrideWith(() => MockCategoriesNotifier([])),
          establishmentsProvider.overrideWith(() => MockEstablishmentsNotifier([])),
          keywordsProvider.overrideWith(() => MockKeywordsNotifier([])),
          settingsProvider.overrideWith(() => MockSettingsNotifier(AppSettings.defaults())),
        ],
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Crie ou selecione uma categoria para ver resultados.'), findsOneWidget);
  });

  testWidgets('EstablishmentsPage allows adding a new establishment', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      createTestWidget(
        child: const EstablishmentsPage(),
        overrides: [
          categoriesProvider.overrideWith(() => MockCategoriesNotifier([mockCategory])),
          establishmentsProvider.overrideWith(() => MockEstablishmentsNotifier([])),
          keywordsProvider.overrideWith(() => MockKeywordsNotifier([mockKeyword])),
          settingsProvider.overrideWith(() => MockSettingsNotifier(AppSettings.defaults())),
        ],
      ),
    );

    await tester.pumpAndSettle();

    // Use a more specific finder for the main name field
    final nameField = find.ancestor(
      of: find.text('Nome'),
      matching: find.byType(TextField),
    ).first;
    
    await tester.enterText(nameField, 'Posto de Gasolina');
    
    // Select keyword Chip
    await tester.tap(find.text('Mercado'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Salvar estabelecimento'));
    await tester.pumpAndSettle();

    // Verify field clear
    expect(find.text('Posto de Gasolina'), findsNothing);
  });

  testWidgets('EstablishmentsPage opens add keyword dialog', (tester) async {
    await tester.pumpWidget(
      createTestWidget(
        child: const EstablishmentsPage(),
        overrides: [
          categoriesProvider.overrideWith(() => MockCategoriesNotifier([mockCategory])),
          establishmentsProvider.overrideWith(() => MockEstablishmentsNotifier([])),
          keywordsProvider.overrideWith(() => MockKeywordsNotifier([])),
          settingsProvider.overrideWith(() => MockSettingsNotifier(AppSettings.defaults())),
        ],
      ),
    );

    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Adicionar palavra-chave'));
    await tester.pumpAndSettle();

    expect(find.text('Nova palavra-chave'), findsOneWidget);
    
    // In the dialog, there is only one TextField
    await tester.enterText(find.byType(TextField).last, 'Combustível');
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();

    expect(find.text('Nova palavra-chave'), findsNothing);
  });
}
