import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:finas_app/core/theme/app_theme.dart';
import 'package:finas_app/features/settings/data/settings_repository.dart';
import 'package:finas_app/features/settings/domain/app_settings.dart';
import 'package:finas_app/features/dashboard/presentation/home_themes.dart';
import 'package:finas_app/main.dart';
import '../../../test/features/expenses/presentation/test_utils.dart';

void main() {
  group('AppTheme Unit Tests', () {
    test('light theme should have light brightness', () {
      final theme = AppTheme.light();
      expect(theme.brightness, Brightness.light);
      expect(theme.useMaterial3, isTrue);
    });

    test('dark theme should have dark brightness', () {
      final theme = AppTheme.dark();
      expect(theme.brightness, Brightness.dark);
      expect(theme.useMaterial3, isTrue);
    });

    test('fromScheme should create theme with correct properties', () {
      const scheme = ColorScheme.light(
        primary: Colors.red,
        surface: Colors.white,
        onSurface: Colors.black,
        outline: Colors.grey,
        surfaceContainerHighest: Colors.blue,
      );
      final theme = AppTheme.fromScheme(scheme);

      expect(theme.colorScheme.primary, Colors.red);
      expect(theme.scaffoldBackgroundColor, Colors.white);
      expect(theme.textTheme.bodyMedium?.color, Colors.black);
      expect(theme.cardTheme.color, scheme.surfaceContainerHighest);
    });

    test('theme components should have correct shapes and styles', () {
      final theme = AppTheme.light();
      
      final buttonStyle = theme.filledButtonTheme.style;
      final shape = buttonStyle?.shape?.resolve({});
      expect(shape, isA<RoundedRectangleBorder>());
      expect((shape as RoundedRectangleBorder).borderRadius, BorderRadius.circular(14));

      expect(theme.inputDecorationTheme.filled, isTrue);
      expect(theme.snackBarTheme.behavior, SnackBarBehavior.floating);
    });
  });

  group('FinasApp Theme Integration', () {
    testWidgets('FinasApp should apply the selected theme from settings', (tester) async {
      await tester.runAsync(() async {
        await initHiveForTest();
        
        final settings = AppSettings.defaults().copyWith(homeThemeId: 'light_sand');

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              settingsProvider.overrideWith(() => MockSettingsNotifier(settings)),
            ],
            child: const FinasApp(),
          ),
        );

        // Advance time to clear splash timer (5 seconds)
        await tester.pump(const Duration(seconds: 6));

        final MaterialApp materialApp = tester.widget(find.byType(MaterialApp));
        
        final BuildContext context = tester.element(find.byType(MaterialApp));
        final themes = homeThemes(context);
        final sandScheme = themes.firstWhere((t) => t.id == 'light_sand').scheme;

        expect(materialApp.theme?.colorScheme.primary, sandScheme.primary);
        expect(materialApp.theme?.brightness, Brightness.light);
      });
    });
  });
}
