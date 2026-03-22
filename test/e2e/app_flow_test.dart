import 'dart:io';
import 'package:flutter/services.dart';
import 'package:finas_app/core/storage/hive_service.dart';
import 'package:finas_app/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:patrol_finders/patrol_finders.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:finas_app/features/settings/domain/app_settings.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('End-to-End App Coverage', () {
    late Directory tempDir;

    setUp(() async {
      // Mock path_provider
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/path_provider'),
        (MethodCall methodCall) async {
          if (methodCall.method == 'getApplicationDocumentsDirectory' || 
              methodCall.method == 'getTemporaryDirectory') {
            final temp = Directory.systemTemp.createTempSync();
            return temp.path;
          }
          return null;
        },
      );

      // Initialize Hive
      tempDir = Directory.systemTemp.createTempSync();
      Hive.init(tempDir.path);
      await HiveService.init();
      await HiveService.clearAll();
      
      // By default, assume onboarding is done for most tests
      final settingsBox = HiveService.box(HiveService.settingsBox);
      final onboardedSettings = AppSettings.defaults().copyWith(hasOnboarded: true);
      await settingsBox.put('settings', onboardedSettings.toMap());
    });

    tearDown(() async {
      await Hive.close();
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    });

    testWidgets('Onboarding Flow: Slide to Finish', (tester) async {
      final $ = PatrolTester(tester: tester, config: const PatrolTesterConfig());
      
      // Override setup for this test: Onboarding NOT done
      final settingsBox = HiveService.box(HiveService.settingsBox);
      final notOnboardedSettings = AppSettings.defaults().copyWith(hasOnboarded: false);
      await settingsBox.put('settings', notOnboardedSettings.toMap());

      await $.pumpWidget(const ProviderScope(child: FinasApp(showSplash: false)));
      await $.pumpAndSettle();

      // Should be in OnboardingPage
      expect($('Controle Total'), findsOneWidget);
      
      // Swipe right to left twice
      await $.tester.drag(find.byType(PageView), const Offset(-400, 0));
      await $.pumpAndSettle();
      expect($('Metas Inteligentes'), findsOneWidget);

      await $.tester.drag(find.byType(PageView), const Offset(-400, 0));
      await $.pumpAndSettle();
      expect($('Análise Premium'), findsOneWidget);
      
      // One more swipe or overscroll triggers completion
      await $.tester.drag(find.byType(PageView), const Offset(-600, 0));
      await $.pumpAndSettle();
      
      // Should now be on Dashboard (Empty State)
      expect($('Crie sua primeira renda para começar.'), findsOneWidget);
    });

    testWidgets('Full User Journey: Incomes, Categories, Establishments, Keywords and Expenses', (tester) async {
      final $ = PatrolTester(tester: tester, config: const PatrolTesterConfig());
      
      await $.pumpWidget(const ProviderScope(child: FinasApp(showSplash: false)));
      await $.pumpAndSettle();

      // 1. Create First Income
      expect($('Crie sua primeira renda para começar.'), findsOneWidget);
      await $('Adicionar renda').tap();
      await $.pumpAndSettle();
      
      await $(TextField).at(0).enterText('Salário Principal');
      await $(TextField).at(1).enterText('5000');
      await $('Salvar renda').scrollTo().tap();
      await $.pumpAndSettle();
      
      expect($('Salário Principal'), findsOneWidget);

      // 2. Create Category
      await $(Icons.settings_outlined).tap(); 
      await $.pumpAndSettle();
      await $('Categorias').scrollTo().tap();
      await $.pumpAndSettle();
      
      await $(Icons.add).tap();
      await $.pumpAndSettle();
      await $(TextField).enterText('Alimentação');
      await $('Salvar').tap();
      await $.pumpAndSettle();
      expect($('Alimentação'), findsOneWidget);

      // 3. Create Establishment
      await $(Icons.arrow_back).tap();
      await $.pumpAndSettle();
      await $('Estabelecimentos').scrollTo().tap();
      await $.pumpAndSettle();
      
      await $(Icons.add).tap();
      await $.pumpAndSettle();
      await $(TextField).enterText('Supermercado X');
      await $('Selecione uma categoria').tap();
      await $.pumpAndSettle();
      await $('Alimentação').tap();
      await $.pumpAndSettle();
      await $('Salvar').tap();
      await $.pumpAndSettle();
      expect($('Supermercado X'), findsOneWidget);

      // 4. Create Keyword
      await $(Icons.arrow_back).tap();
      await $.pumpAndSettle();
      await $('Palavras chave').scrollTo().tap();
      await $.pumpAndSettle();
      
      await $(TextField).enterText('Mensal');
      await $('Adicionar palavra-chave').tap();
      await $.pumpAndSettle();
      expect($('Mensal'), findsOneWidget);
      
      // Close modal
      await $.tester.tapAt(const Offset(10, 10)); 
      await $.pumpAndSettle();

      // 5. Create Expense
      await $(Icons.add_circle_outline).tap(); // Tab Gasto
      await $.pumpAndSettle();
      await $(Icons.add).tap(); 
      await $.pumpAndSettle();
      
      await $(TextField).containing('Valor').enterText('250,00');
      await $('Categoria').scrollTo().tap();
      await $('Alimentação').tap();
      await $.pumpAndSettle();
      
      // Select Establishment
      await $('Estabelecimento').scrollTo().tap();
      await $('Supermercado X').tap();
      await $.pumpAndSettle();

      // Select Keyword
      await $('Mensal').scrollTo().tap();
      
      await $('Salvar gasto').scrollTo().tap();
      await $.pumpAndSettle();
      
      expect($('250,00'), findsOneWidget);
    });

    testWidgets('Settings Flow: Currency and Theme', (tester) async {
      final $ = PatrolTester(tester: tester, config: const PatrolTesterConfig());
      
      await $.pumpWidget(const ProviderScope(child: FinasApp(showSplash: false)));
      await $.pumpAndSettle();
      
      // Setup income
      await $('Adicionar renda').tap();
      await $.pumpAndSettle();
      await $(TextField).at(0).enterText('Mock');
      await $(TextField).at(1).enterText('1000');
      await $('Salvar renda').tap();
      await $.pumpAndSettle();

      await $(Icons.settings_outlined).tap();
      await $.pumpAndSettle();

      // Change Currency
      await $('Símbolo da moeda').tap();
      await $.pumpAndSettle();
      await $(TextField).enterText('USD');
      await $('Salvar').tap();
      await $.pumpAndSettle();
      expect($('USD'), findsWidgets);

      // Change Theme
      await $('Tema do app').tap();
      await $.pumpAndSettle();
      await $.tester.tap(find.byType(ListTile).first);
      await $.pumpAndSettle();
    });

    testWidgets('Recurring Expense and Multiple Incomes', (tester) async {
      final $ = PatrolTester(tester: tester, config: const PatrolTesterConfig());
      
      await $.pumpWidget(const ProviderScope(child: FinasApp(showSplash: false)));
      await $.pumpAndSettle();

      // 1. Create Two Incomes
      await $('Adicionar renda').tap();
      await $.pumpAndSettle();
      await $(TextField).at(0).enterText('Renda A');
      await $(TextField).at(1).enterText('3000');
      await $('Salvar renda').tap();
      await $.pumpAndSettle();

      await $(Icons.settings_outlined).tap();
      await $.pumpAndSettle();
      await $('Rendas').scrollTo().tap();
      await $.pumpAndSettle();
      await $(Icons.add).tap();
      await $.pumpAndSettle();
      await $(TextField).at(0).enterText('Renda B');
      await $(TextField).at(1).enterText('4000');
      await $('Salvar renda').tap();
      await $.pumpAndSettle();

      // 2. Create Category
      await $(Icons.arrow_back).tap();
      await $.pumpAndSettle();
      await $('Categorias').scrollTo().tap();
      await $.pumpAndSettle();
      await $(Icons.add).tap();
      await $.pumpAndSettle();
      await $(TextField).enterText('Fixos');
      await $('Salvar').tap();
      await $.pumpAndSettle();

      // 3. Create Recurring Expense
      await $(Icons.add_circle_outline).tap();
      await $.pumpAndSettle();
      await $(Icons.add).tap();
      await $.pumpAndSettle();
      await $(TextField).containing('Valor').enterText('1000');
      await $('Categoria').tap();
      await $('Fixos').tap();
      await $.pumpAndSettle();
      await $('Gasto recorrente').tap(); 
      await $('Salvar gasto').tap();
      await $.pumpAndSettle();

      // 4. Switch Income on Dashboard
      await $(Icons.dashboard_outlined).tap();
      await $.pumpAndSettle();
      await $('Renda atual').tap();
      await $.pumpAndSettle();
      await $('Renda B').tap();
      await $.pumpAndSettle();
      
      expect($('Renda B'), findsOneWidget);
    });

    testWidgets('Limits and Overspending Validation', (tester) async {
      final $ = PatrolTester(tester: tester, config: const PatrolTesterConfig());
      
      await $.pumpWidget(const ProviderScope(child: FinasApp(showSplash: false)));
      await $.pumpAndSettle();

      // Setup
      await $('Adicionar renda').tap();
      await $.pumpAndSettle();
      await $(TextField).at(0).enterText('Salário');
      await $(TextField).at(1).enterText('2000');
      await $('Salvar renda').tap();
      await $.pumpAndSettle();

      await $(Icons.settings_outlined).tap();
      await $.pumpAndSettle();
      await $('Categorias').scrollTo().tap();
      await $.pumpAndSettle();
      await $(Icons.add).tap();
      await $.pumpAndSettle();
      await $(TextField).enterText('Lazer');
      await $('Salvar').tap();
      await $.pumpAndSettle();

      // 1. Create Limit
      await $(Icons.speed_outlined).tap();
      await $.pumpAndSettle();
      await $(Icons.add).tap();
      await $.pumpAndSettle();
      await $('Categoria').tap();
      await $('Lazer').tap();
      await $.pumpAndSettle();
      await $(TextField).containing('Valor').enterText('500');
      await $('Salvar').tap();
      await $.pumpAndSettle();
      expect($('500,00'), findsOneWidget);

      // 2. Try to spend more than available
      await $(Icons.add_circle_outline).tap();
      await $.pumpAndSettle();
      await $(Icons.add).tap();
      await $.pumpAndSettle();
      await $(TextField).containing('Valor').enterText('2500');
      await $('Categoria').tap();
      await $('Lazer').tap();
      await $.pumpAndSettle();
      await $('Salvar gasto').tap();
      await $.pumpAndSettle();
      
      expect($('Saldo insuficiente para este período.'), findsOneWidget);
    });
  });
}
