import 'package:flutter_test/flutter_test.dart';
import 'package:finas_app/features/settings/domain/app_settings.dart';

void main() {
  group('AppSettings Model', () {
    test('defaults() should return standard values', () {
      final settings = AppSettings.defaults();
      expect(settings.currencySymbol, 'R\$');
      expect(settings.enableHaptics, isTrue);
      expect(settings.themeMode, 'system');
      expect(settings.hasOnboarded, isFalse);
    });

    test('fromMap/toMap should be consistent', () {
      final settings = AppSettings.defaults().copyWith(currencySymbol: 'USD');
      final map = settings.toMap();
      final result = AppSettings.fromMap(map);
      
      expect(result.currencySymbol, 'USD');
      expect(result.enableHaptics, settings.enableHaptics);
      expect(result.homeThemeId, settings.homeThemeId);
    });

    test('copyWith should return a new object with updated fields', () {
      final settings = AppSettings.defaults();
      final updated = settings.copyWith(enableHaptics: false, currencySymbol: '€');
      
      expect(updated.enableHaptics, false);
      expect(updated.currencySymbol, '€');
      expect(updated.themeMode, settings.themeMode);
    });
  });
}
