import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/hive_service.dart';
import '../domain/app_settings.dart';

final settingsProvider =
    NotifierProvider<SettingsNotifier, AppSettings>(SettingsNotifier.new);

class SettingsNotifier extends Notifier<AppSettings> {
  static const _settingsKey = 'settings';

  @override
  AppSettings build() {
    final box = HiveService.box(HiveService.settingsBox);
    final raw = box.get(_settingsKey);
    if (raw == null) {
      final defaults = AppSettings.defaults();
      box.put(_settingsKey, defaults.toMap());
      return defaults;
    }
    return AppSettings.fromMap(raw);
  }

  void update(AppSettings settings) {
    HiveService.box(HiveService.settingsBox)
        .put(_settingsKey, settings.toMap());
    state = settings;
  }

  void updateCurrency(String symbol) {
    update(state.copyWith(currencySymbol: symbol));
  }

  void toggleHaptics(bool enabled) {
    update(state.copyWith(enableHaptics: enabled));
  }

  void updateThemeMode(String mode) {
    update(state.copyWith(themeMode: mode));
  }

  void setOnboarded(bool value) {
    update(state.copyWith(hasOnboarded: value));
  }

  void selectIncome(String? incomeId) {
    update(state.copyWith(selectedIncomeId: incomeId));
  }

  void updateHomeBlockOrder(List<String> order) {
    update(state.copyWith(homeBlockOrder: order));
  }

  void updateHomeInfoOrder(List<String> order) {
    update(state.copyWith(homeInfoOrder: order));
  }

  void updateHomeQuickOrder(List<String> order) {
    update(state.copyWith(homeQuickOrder: order));
  }

  void updateHomePinnedQuick(String? id) {
    update(state.copyWith(homePinnedQuick: id));
  }

  void updateHomeChartsOrder(List<String> order) {
    update(state.copyWith(homeChartsOrder: order));
  }

  void updateHomeChartsVisible(List<String> visible) {
    update(state.copyWith(homeChartsVisible: visible));
  }

  void updateHomeTheme(String themeId) {
    update(state.copyWith(homeThemeId: themeId));
  }
}
