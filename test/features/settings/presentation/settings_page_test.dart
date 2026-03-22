import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:go_router/go_router.dart';
import 'package:finas_app/features/settings/presentation/settings_page.dart';
import 'package:finas_app/features/settings/data/settings_repository.dart';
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

  GoRouter createRouter(Widget child) {
    return GoRouter(
      initialLocation: '/test',
      routes: [
        GoRoute(
          path: '/test',
          builder: (context, state) => child,
        ),
        GoRoute(
          path: '/incomes',
          builder: (context, state) => const Scaffold(body: Text('Incomes Page')),
        ),
        GoRoute(
          path: '/terms',
          builder: (context, state) => const Scaffold(body: Text('Terms Page')),
        ),
      ],
    );
  }

  testWidgets('SettingsPage shows core options and toggles haptics', (tester) async {
    final router = createRouter(const SettingsPage());
    await tester.pumpWidget(
      createTestWidgetWithRouter(
        child: const SettingsPage(),
        router: router,
        overrides: [
          // Use real notifier
        ],
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Configurações'), findsOneWidget);
    expect(find.text('Haptics'), findsOneWidget);

    final switchFinder = find.byType(Switch);
    expect(tester.widget<Switch>(switchFinder).value, isTrue);

    await tester.tap(switchFinder);
    await tester.pumpAndSettle();

    final container = ProviderScope.containerOf(tester.element(find.byType(SettingsPage)));
    expect(container.read(settingsProvider).enableHaptics, isFalse);
  });

  testWidgets('SettingsPage allows changing currency symbol', (tester) async {
    final router = createRouter(const SettingsPage());
    await tester.pumpWidget(
      createTestWidgetWithRouter(
        child: const SettingsPage(),
        router: router,
        overrides: [],
      ),
    );

    await tester.pumpAndSettle();

    await tester.tap(find.text('Símbolo da moeda'));
    await tester.pumpAndSettle();

    expect(find.text('Moeda'), findsOneWidget);
    
    final textField = find.byType(TextField).last;
    await tester.enterText(textField, 'USD');
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();

    expect(find.text('USD'), findsWidgets);
  });

  testWidgets('SettingsPage navigates to child pages', (tester) async {
    final router = createRouter(const SettingsPage());
    await tester.pumpWidget(
      createTestWidgetWithRouter(
        child: const SettingsPage(),
        router: router,
        overrides: [],
      ),
    );

    await tester.pumpAndSettle();

    // Scroll to find elements if needed, but SettingsPage is usually short or fits
    await tester.tap(find.text('Rendas'));
    await tester.pumpAndSettle();

    expect(find.text('Incomes Page'), findsOneWidget);
  });

  testWidgets('SettingsPage shows Theme Picker', (tester) async {
    final router = createRouter(const SettingsPage());
    await tester.pumpWidget(
      createTestWidgetWithRouter(
        child: const SettingsPage(),
        router: router,
        overrides: [],
      ),
    );

    await tester.pumpAndSettle();

    await tester.tap(find.text('Tema do app'));
    await tester.pumpAndSettle();

    expect(find.text('Dark Azul'), findsOneWidget);
    expect(find.text('Light Areia'), findsOneWidget);
    
    // Tap on Light Areia
    await tester.tap(find.text('Light Areia'));
    await tester.pumpAndSettle();

    final container = ProviderScope.containerOf(tester.element(find.byType(SettingsPage)));
    expect(container.read(settingsProvider).homeThemeId, 'light_sand');
  });
}
