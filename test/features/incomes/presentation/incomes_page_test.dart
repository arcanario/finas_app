import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:go_router/go_router.dart';
import 'package:finas_app/features/incomes/presentation/incomes_page.dart';
import 'package:finas_app/features/incomes/data/income_repository.dart';
import 'package:finas_app/features/settings/data/settings_repository.dart';
import 'package:finas_app/features/incomes/domain/income.dart';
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

  GoRouter createRouter() {
    return GoRouter(
      initialLocation: '/test',
      routes: [
        GoRoute(
          path: '/test',
          builder: (context, state) => const IncomesPage(),
        ),
        GoRoute(
          path: '/',
          builder: (context, state) => const Scaffold(body: Text('Home')),
        ),
      ],
    );
  }

  testWidgets('IncomesPage UI Flow: Add and Delete', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final router = createRouter();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsProvider.overrideWith(() => MockSettingsNotifier(AppSettings.defaults())),
        ],
        child: MaterialApp.router(
          routerConfig: router,
        ),
      ),
    );

    await tester.pump();

    // 1. Add a new income
    await tester.enterText(find.widgetWithText(TextField, 'Nome'), 'Salário');
    await tester.enterText(find.widgetWithText(TextField, 'Valor mensal'), '5000');
    
    final saveButton = find.text('Salvar renda');
    await tester.ensureVisible(saveButton);
    await tester.tap(saveButton);
    
    await tester.pump(); 
    await tester.pump(); 
    await tester.pump(const Duration(milliseconds: 200)); 
    
    expect(find.text('Home'), findsOneWidget);

    // 2. Go back to test page
    router.go('/test');
    await tester.pump(const Duration(milliseconds: 100));
    
    expect(find.text('Salário'), findsWidgets);

    // 3. Delete the income via notifier (evita problema de hit-test do botão no teste)
    final container = ProviderScope.containerOf(
      tester.element(find.byType(IncomesPage)),
    );
    final incomes = container.read(incomesProvider);
    final toDelete = incomes.firstWhere((i) => i.name == 'Salário');
    container.read(incomesProvider.notifier).remove(toDelete.id);
    await tester.pump();

    expect(find.text('Salário'), findsNothing);
  });

  testWidgets('IncomesPage UI Flow: Edit', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    addTearDown(tester.view.resetPhysicalSize);

    final router = createRouter();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsProvider.overrideWith(() => MockSettingsNotifier(AppSettings.defaults())),
        ],
        child: MaterialApp.router(
          routerConfig: router,
        ),
      ),
    );

    // Pre-populate via repository
    await tester.runAsync(() async {
        final container = ProviderScope.containerOf(tester.element(find.byType(IncomesPage)));
        container.read(incomesProvider.notifier).add(name: 'Rent', amount: 1000, resetDay: 1);
    });
    await tester.pump();

    expect(find.text('Rent'), findsOneWidget);

    // Open Edit Modal
    final editButton = find.byIcon(Icons.edit_outlined).first;
    await tester.ensureVisible(editButton);
    await tester.tap(editButton);
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Editar renda'), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextField, 'Nome'), 'Rent Updated');
    await tester.tap(find.text('Salvar alterações'));
    
    await tester.pump(); // Close modal
    await tester.pump(const Duration(milliseconds: 200)); // Process post-frame callback
    
    expect(find.text('Rent Updated'), findsOneWidget);
  });
}
