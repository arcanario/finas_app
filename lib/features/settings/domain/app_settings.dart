class AppSettings {
  const AppSettings({
    required this.currencySymbol,
    required this.enableHaptics,
    required this.themeMode,
    required this.hasOnboarded,
    required this.homeBlockOrder,
    required this.homeInfoOrder,
    required this.homeQuickOrder,
    required this.homePinnedQuick,
    required this.homeChartsOrder,
    required this.homeChartsVisible,
    required this.homeThemeId,
    this.selectedIncomeId,
  });

  final String currencySymbol;
  final bool enableHaptics;
  final String themeMode;
  final bool hasOnboarded;
  final List<String> homeBlockOrder;
  final List<String> homeInfoOrder;
  final List<String> homeQuickOrder;
  final String? homePinnedQuick;
  final List<String> homeChartsOrder;
  final List<String> homeChartsVisible;
  final String homeThemeId;
  final String? selectedIncomeId;

  AppSettings copyWith({
    String? currencySymbol,
    bool? enableHaptics,
    String? themeMode,
    bool? hasOnboarded,
    List<String>? homeBlockOrder,
    List<String>? homeInfoOrder,
    List<String>? homeQuickOrder,
    String? homePinnedQuick,
    List<String>? homeChartsOrder,
    List<String>? homeChartsVisible,
    String? homeThemeId,
    String? selectedIncomeId,
  }) {
    return AppSettings(
      currencySymbol: currencySymbol ?? this.currencySymbol,
      enableHaptics: enableHaptics ?? this.enableHaptics,
      themeMode: themeMode ?? this.themeMode,
      hasOnboarded: hasOnboarded ?? this.hasOnboarded,
      homeBlockOrder: homeBlockOrder ?? this.homeBlockOrder,
      homeInfoOrder: homeInfoOrder ?? this.homeInfoOrder,
      homeQuickOrder: homeQuickOrder ?? this.homeQuickOrder,
      homePinnedQuick: homePinnedQuick ?? this.homePinnedQuick,
      homeChartsOrder: homeChartsOrder ?? this.homeChartsOrder,
      homeChartsVisible: homeChartsVisible ?? this.homeChartsVisible,
      homeThemeId: homeThemeId ?? this.homeThemeId,
      selectedIncomeId: selectedIncomeId ?? this.selectedIncomeId,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'currencySymbol': currencySymbol,
      'enableHaptics': enableHaptics,
      'themeMode': themeMode,
      'hasOnboarded': hasOnboarded,
      'homeBlockOrder': homeBlockOrder,
      'homeInfoOrder': homeInfoOrder,
      'homeQuickOrder': homeQuickOrder,
      'homePinnedQuick': homePinnedQuick,
      'homeChartsOrder': homeChartsOrder,
      'homeChartsVisible': homeChartsVisible,
      'homeThemeId': homeThemeId,
      'selectedIncomeId': selectedIncomeId,
    };
  }

  factory AppSettings.fromMap(Map<dynamic, dynamic> map) {
    final blockOrder =
        (map['homeBlockOrder'] as List?)?.map((e) => e.toString()).toList();
    final infoOrder =
        (map['homeInfoOrder'] as List?)?.map((e) => e.toString()).toList();
    final quickOrder =
        (map['homeQuickOrder'] as List?)?.map((e) => e.toString()).toList();
    final chartsOrder =
        (map['homeChartsOrder'] as List?)?.map((e) => e.toString()).toList();
    final chartsVisible =
        (map['homeChartsVisible'] as List?)?.map((e) => e.toString()).toList();
    return AppSettings(
      currencySymbol: map['currencySymbol'] as String,
      enableHaptics: map['enableHaptics'] as bool? ?? true,
      themeMode: map['themeMode'] as String? ?? 'system',
      hasOnboarded: map['hasOnboarded'] as bool? ?? false,
      homeBlockOrder: blockOrder ??
          const ['income', 'info', 'quick', 'sections'],
      homeInfoOrder: infoOrder ??
          const ['income', 'expenses', 'balance', 'day'],
      homeQuickOrder: quickOrder ??
          const ['dashboard', 'expenses', 'limits'],
      homePinnedQuick: map['homePinnedQuick'] as String?,
      homeChartsOrder: chartsOrder ??
          const [
            'categoryShare',
            'dailyExpenses',
            'cumulative',
            'weekday',
            'topCategories',
            'topEstablishments',
          ],
      homeChartsVisible: chartsVisible ??
          const [
            'categoryShare',
            'dailyExpenses',
            'cumulative',
            'weekday',
            'topCategories',
            'topEstablishments',
          ],
      homeThemeId: map['homeThemeId'] as String? ?? 'dark_default',
      selectedIncomeId: map['selectedIncomeId'] as String?,
    );
  }

  factory AppSettings.defaults() {
    return const AppSettings(
      currencySymbol: 'R\$',
      enableHaptics: true,
      themeMode: 'system',
      hasOnboarded: false,
      homeBlockOrder: ['income', 'info', 'quick', 'sections'],
      homeInfoOrder: ['income', 'expenses', 'balance', 'day'],
      homeQuickOrder: ['dashboard', 'expenses', 'limits'],
      homePinnedQuick: null,
      homeChartsOrder: [
        'categoryShare',
        'dailyExpenses',
        'cumulative',
        'weekday',
        'topCategories',
        'topEstablishments',
      ],
      homeChartsVisible: [
        'categoryShare',
        'dailyExpenses',
        'cumulative',
        'weekday',
        'topCategories',
        'topEstablishments',
      ],
      homeThemeId: 'dark_default',
      selectedIncomeId: null,
    );
  }
}
