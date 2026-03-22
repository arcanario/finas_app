import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:finas_app/features/settings/data/settings_repository.dart';
import 'package:finas_app/features/settings/domain/app_settings.dart';
import 'package:finas_app/core/storage/hive_service.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../expenses/presentation/test_utils.dart';

void main() {
  group('SettingsNotifier Integration', () {
    setUp(() async {
      await initHiveForTest();
    });

    tearDown(() async {
      await Hive.deleteFromDisk();
    });

    test('initial state should be defaults when box is empty', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final settings = container.read(settingsProvider);
      expect(settings.currencySymbol, 'R\$');
      expect(settings.enableHaptics, isTrue);
    });

    test('initial state should load from box', () async {
      final box = HiveService.box(HiveService.settingsBox);
      final settings = AppSettings.defaults().copyWith(currencySymbol: 'USD');
      await box.put('settings', settings.toMap());

      final container = ProviderContainer();
      addTearDown(container.dispose);

      final state = container.read(settingsProvider);
      expect(state.currencySymbol, 'USD');
    });

    test('update methods should update state and box', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(settingsProvider.notifier);
      
      notifier.updateCurrency('€');
      expect(container.read(settingsProvider).currencySymbol, '€');

      notifier.toggleHaptics(false);
      expect(container.read(settingsProvider).enableHaptics, false);

      notifier.updateHomeTheme('light_mint');
      expect(container.read(settingsProvider).homeThemeId, 'light_mint');

      final box = HiveService.box(HiveService.settingsBox);
      expect(box.get('settings')?['currencySymbol'], '€');
    });

    test('updateHomeBlockOrder and other list updates', () {
        final container = ProviderContainer();
        addTearDown(container.dispose);

        final notifier = container.read(settingsProvider.notifier);
        final newOrder = ['info', 'income', 'quick', 'sections'];
        
        notifier.updateHomeBlockOrder(newOrder);
        expect(container.read(settingsProvider).homeBlockOrder, newOrder);
    });
  });
}
