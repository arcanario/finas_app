import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:group_button/group_button.dart';
import 'package:intl/intl.dart';
import 'package:rive/rive.dart' hide LinearGradient;
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

import '../../../core/utils/formatters.dart';
import '../../categories/data/category_repository.dart';
import '../../categories/domain/category.dart';
import '../../dashboard/data/dashboard_repository.dart';
import '../../establishments/data/establishment_repository.dart';
import '../../establishments/domain/establishment.dart';
import '../../expenses/data/expense_repository.dart';
import '../../expenses/domain/expense.dart';
import '../../expenses/presentation/add_expense_page.dart';
import '../../incomes/data/income_repository.dart';
import '../../incomes/domain/income.dart';
import '../../keywords/data/keyword_repository.dart';
import '../../limits/data/limit_repository.dart';
import '../../limits/domain/limit.dart';
import '../../settings/data/settings_repository.dart';
import '../../settings/domain/app_settings.dart';
import '../../../shared/widgets/centered_modal.dart';

class DashboardPage extends ConsumerStatefulWidget {
  const DashboardPage({super.key});

  @override
  ConsumerState<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends ConsumerState<DashboardPage> {
  _HomeSection _section = _HomeSection.dashboard;
  bool _didInitSection = false;

  @override
  Widget build(BuildContext context) {
    final incomes = ref.watch(incomesProvider);
    final expenses = ref.watch(expensesProvider);
    final categories = ref.watch(categoriesProvider);
    final settings = ref.watch(settingsProvider);
    final summary = ref.watch(dashboardSummaryProvider);
    final periodAnchor = ref.watch(dashboardPeriodProvider);
    final limits = ref.watch(limitsProvider);
    final establishments = ref.watch(establishmentsProvider);

    ref.listen<String?>(
      settingsProvider.select((value) => value.selectedIncomeId),
      (previous, next) {
        if (previous != next) {
          ref.read(dashboardPeriodProvider.notifier).state = DateTime.now();
        }
      },
    );

    if (incomes.isEmpty || summary == null) {
      return _EmptyState(
        onCreate: () => context.push('/incomes'),
      );
    }

    final selectedIncome = summary.income;
    final period = incomePeriodForDate(selectedIncome, periodAnchor);

    final incomeExpenses = expandRecurringExpenses(
      expenses.where((expense) => expense.incomeId == selectedIncome.id).toList(),
      period.start,
      period.end,
      incomes,
    );

    final totalExpenses = summary.totalExpenses;
    final balance = summary.balance;
    final sections = _buildSections(incomeExpenses, categories);
    final dailyExpenses = _buildDailyExpenses(incomeExpenses, period);
    final categoryTotals = _categoryTotals(incomeExpenses);
    final incomeLimits = limits
        .where(
          (limit) => limit.incomeId == selectedIncome.id && limit.isActive,
        )
        .toList(growable: false);

    if (!_didInitSection) {
      _section = _sectionFromPinned(settings.homePinnedQuick);
      _didInitSection = true;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Home'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => context.push('/home/edit'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _PeriodSelector(
            label: _periodLabel(period),
            onPrevious: () => ref
                .read(dashboardPeriodProvider.notifier)
                .state = previousIncomePeriodStart(
              selectedIncome,
              period.start,
            ),
            onNext: () => ref
                .read(dashboardPeriodProvider.notifier)
                .state = nextIncomePeriodStart(
              selectedIncome,
              period.start,
            ),
          ),
          const SizedBox(height: 16),
          ..._buildHomeBlocks(
            context: context,
            settings: settings,
            incomes: incomes,
            selectedIncome: selectedIncome,
            selectedPeriod: period,
            totalExpenses: totalExpenses,
            balance: balance,
            sections: sections,
            dailyExpenses: dailyExpenses,
            categoryTotals: categoryTotals,
            categories: categories,
            incomeExpenses: incomeExpenses,
            incomeLimits: incomeLimits,
            establishments: establishments,
            currencySymbol: settings.currencySymbol,
            effectiveIncomeAmount:
                selectedIncome.amountForMonth(period.start),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildHomeBlocks({
    required BuildContext context,
    required AppSettings settings,
    required List<Income> incomes,
    required Income selectedIncome,
    required DashboardPeriod selectedPeriod,
    required double totalExpenses,
    required double balance,
    required List<_CategorySlice> sections,
    required List<_DailyExpenseData> dailyExpenses,
    required Map<String, double> categoryTotals,
    required List<Category> categories,
    required List<Expense> incomeExpenses,
    required List<Limit> incomeLimits,
    required List<Establishment> establishments,
    required String currencySymbol,
    required double effectiveIncomeAmount,
  }) {
    final blockOrder = settings.homeBlockOrder.isEmpty
        ? const ['income', 'info', 'quick', 'sections']
        : settings.homeBlockOrder;
    final infoOrder = _normalizeOrder(
      settings.homeInfoOrder,
      const ['income', 'expenses', 'balance', 'day'],
    );
    final quickOrder = settings.homeQuickOrder.isEmpty
        ? const ['dashboard', 'expenses', 'limits']
        : settings.homeQuickOrder;

    final infoItems = <String, Widget>{
      'income': _StatCard(
        title: 'Renda',
        value: Formatters.currency(
          effectiveIncomeAmount,
          symbol: currencySymbol,
        ),
        tone: StatTone.primary,
        badge: _buildIncomeResetBadge(
          context,
          selectedIncome,
          selectedPeriod,
        ),
        forceLargeValue: true,
      ),
      'expenses': _StatCard(
        title: 'Gastos totais',
        value: Formatters.currency(
          totalExpenses,
          symbol: currencySymbol,
        ),
        tone: StatTone.warning,
      ),
      'balance': _StatCard(
        title: balance < 0 ? 'Déficit' : 'Saldo',
        value: Formatters.currency(
          balance,
          symbol: currencySymbol,
        ),
        tone: balance < 0 ? StatTone.warning : StatTone.success,
      ),
      'day': _HomeDayHeader(day: DateTime.now()),
    };

    final quickItemsMap = <String, _QuickMenuItem>{
      'dashboard': const _QuickMenuItem(
        section: _HomeSection.dashboard,
        title: 'Dados',
        icon: PhosphorIcon(
          PhosphorIconsBold.chartBar,
          size: 28,
          semanticLabel: 'Dados',
        ),
      ),
      'expenses': const _QuickMenuItem(
        section: _HomeSection.expenses,
        title: 'Últimos gastos',
        icon: PhosphorIcon(
          PhosphorIconsBold.wallet,
          size: 28,
          semanticLabel: 'Últimos gastos',
        ),
      ),
      'limits': const _QuickMenuItem(
        section: _HomeSection.limits,
        title: 'Limites',
        icon: PhosphorIcon(
          PhosphorIconsBold.calendarBlank,
          size: 28,
          semanticLabel: 'Limites',
        ),
      ),
    };

    final quickItems = [
      for (final id in quickOrder)
        if (quickItemsMap.containsKey(id)) quickItemsMap[id]!,
    ];

    final sectionsBlock = _section == _HomeSection.dashboard
        ? _DashboardSection(
            sections: sections,
            dailyExpenses: dailyExpenses,
            categoryTotals: categoryTotals,
            categories: categories,
            totalExpenses: totalExpenses,
            selectedIncome: selectedIncome,
            currencySymbol: currencySymbol,
            chartOrder: settings.homeChartsOrder,
            chartVisible: settings.homeChartsVisible,
            expenses: incomeExpenses,
            establishments: establishments,
          )
        : _section == _HomeSection.expenses
            ? _ExpensesSection(
                expenses: incomeExpenses,
                categories: categories,
                incomes: incomes,
                currencySymbol: currencySymbol,
              )
            : _LimitsInfoSection(
                incomeLimits: incomeLimits,
                categories: categories,
                totalExpenses: totalExpenses,
                categoryTotals: _categoryTotals(incomeExpenses),
                selectedIncome: selectedIncome,
                currencySymbol: currencySymbol,
              );

    final blocks = <String, Widget>{
      'income': Column(
        children: [
          _IncomeSelectorCard(
            income: selectedIncome,
            total: selectedIncome.amount,
            currencySymbol: currencySymbol,
            onTap: () async {
              final incomeId = await showCenteredModal<String>(
                context: context,
                title: 'Selecionar renda',
                child: _IncomePicker(
                  incomes: incomes,
                  selectedId: selectedIncome.id,
                ),
              );
              if (incomeId != null) {
                ref.read(settingsProvider.notifier).selectIncome(incomeId);
                ref.read(dashboardPeriodProvider.notifier).state =
                    DateTime.now();
              }
            },
          ).animate().fadeIn(duration: 450.ms).slideY(begin: 0.1),
        ],
      ),
      'info': Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 2.0,
            children: [
              for (final id in infoOrder)
                if (infoItems.containsKey(id)) infoItems[id]!,
            ],
          ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.1),
        ],
      ),
      'quick': Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Acesso rápido',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          _QuickMenu(
            section: _section,
            onChanged: (value) {
              setState(() => _section = value);
              ref
                  .read(settingsProvider.notifier)
                  .updateHomePinnedQuick(_pinnedKeyForSection(value));
            },
            items: quickItems,
          ),
        ],
      ),
      'sections': Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  _dataSubtitleForSection(_section),
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(
                        fontWeight: FontWeight.w700,
                        color:
                            Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
              ),
              if (_section == _HomeSection.dashboard)
                IconButton(
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => context.push('/home/charts/edit'),
                ),
            ],
          ),
          const SizedBox(height: 12),
          sectionsBlock,
        ],
      ),
    };

    return [
      for (final blockId in blockOrder) ...[
        if (blocks.containsKey(blockId)) blocks[blockId]!,
        const SizedBox(height: 16),
      ],
    ];
  }

  String _dataSubtitleForSection(_HomeSection section) {
    return switch (section) {
      _HomeSection.dashboard => 'Gráficos',
      _HomeSection.limits => 'Uso de limites',
      _HomeSection.expenses => 'Últimos gastos',
    };
  }

  _HomeSection _sectionFromPinned(String? pinned) {
    return switch (pinned) {
      'expenses' => _HomeSection.expenses,
      'limits' => _HomeSection.limits,
      _ => _HomeSection.dashboard,
    };
  }


  String _pinnedKeyForSection(_HomeSection section) {
    return switch (section) {
      _HomeSection.expenses => 'expenses',
      _HomeSection.limits => 'limits',
      _HomeSection.dashboard => 'dashboard',
    };
  }

  List<String> _normalizeOrder(
    List<String> order,
    List<String> defaults,
  ) {
    final set = {...order};
    final normalized = [
      for (final id in order)
        if (defaults.contains(id)) id,
    ];
    for (final id in defaults) {
      if (!set.contains(id)) normalized.add(id);
    }
    return normalized;
  }

  List<_CategorySlice> _buildSections(
    List<Expense> expenses,
    List<Category> categories,
  ) {
    if (expenses.isEmpty || categories.isEmpty) return [];
    final totals = <String, double>{};
    for (final expense in expenses) {
      totals.update(
        expense.categoryId,
        (value) => value + expense.amount,
        ifAbsent: () => expense.amount,
      );
    }
    final totalValue =
        totals.values.fold<double>(0, (sum, value) => sum + value);
    return totals.entries.map((entry) {
      final category = categories.firstWhere(
        (item) => item.id == entry.key,
        orElse: () => categories.first,
      );
      var percent = totalValue == 0 ? 0.0 : entry.value / totalValue;
      if (percent < 0) percent = 0.0;
      if (percent > 1) percent = 1.0;
      return _CategorySlice(
        label: category.name,
        value: entry.value,
        color: Color(category.color),
        percent: percent,
      );
    }).toList(growable: false);
  }

  Map<String, double> _categoryTotals(List<Expense> expenses) {
    final totals = <String, double>{};
    for (final expense in expenses) {
      totals.update(
        expense.categoryId,
        (value) => value + expense.amount,
        ifAbsent: () => expense.amount,
      );
    }
    return totals;
  }

  List<_DailyExpenseData> _buildDailyExpenses(
    List<Expense> expenses,
    DashboardPeriod period,
  ) {
    if (expenses.isEmpty) return [];
    final today = DateTime.now();
    final endDate = period.contains(today)
        ? DateTime(today.year, today.month, today.day)
        : DateTime(period.end.year, period.end.month, period.end.day);
    final days = <DateTime>[];
    for (var i = 6; i >= 0; i -= 1) {
      final date = DateTime(endDate.year, endDate.month, endDate.day)
          .subtract(Duration(days: i));
      if (!date.isBefore(period.start)) {
        days.add(date);
      }
    }
    final totals = <String, double>{
      for (final date in days) Formatters.shortDayLabel(date): 0.0
    };
    for (final expense in expenses) {
      final key = Formatters.shortDayLabel(expense.date);
      if (totals.containsKey(key)) {
        totals.update(key, (value) => value + expense.amount);
      }
    }
    return [
      for (final date in days)
        _DailyExpenseData(
          label: Formatters.shortDayLabel(date),
          total: totals[Formatters.shortDayLabel(date)] ?? 0,
        ),
    ];
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onCreate});

  final VoidCallback onCreate;
  static const _emptyRiveUrl =
      'https://public.rive.app/community/runtime-files/7166-13754-money.riv';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Home')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: 160,
                child: RiveAnimation.network(_emptyRiveUrl, fit: BoxFit.contain),
              ),
              const SizedBox(height: 12),
              const Text('Crie sua primeira renda para começar.'),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: onCreate,
                child: const Text('Adicionar renda'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _IncomePicker extends StatelessWidget {
  const _IncomePicker({
    required this.incomes,
    required this.selectedId,
  });

  final List<Income> incomes;
  final String selectedId;

  @override
  Widget build(BuildContext context) {
    final labels = [for (final income in incomes) income.name];
    final values = [for (final income in incomes) income.id];
    final selectedIndex = values.indexOf(selectedId);
    final controller = GroupButtonController(
      selectedIndex: selectedIndex >= 0 ? selectedIndex : null,
    );
    return ListView(
      shrinkWrap: true,
      children: [
        GroupButton(
          buttons: labels,
          controller: controller,
          isRadio: true,
          onSelected: (_, index, __) =>
              Navigator.of(context).pop(values[index]),
          options: GroupButtonOptions(
            groupingType: GroupingType.wrap,
            spacing: 10,
            runSpacing: 10,
            borderRadius: BorderRadius.circular(14),
            selectedColor: Theme.of(context).colorScheme.primaryContainer,
            unselectedColor:
                Theme.of(context).colorScheme.surfaceContainerHighest,
            selectedTextStyle: Theme.of(context)
                .textTheme
                .labelLarge
                ?.copyWith(
                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                ),
            unselectedTextStyle: Theme.of(context)
                .textTheme
                .labelLarge
                ?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
            buttonHeight: 44,
          ),
        ),
      ],
    );
  }
}

enum StatTone { primary, warning, success }

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.title,
    required this.value,
    required this.tone,
    this.badge,
    this.forceLargeValue = false,
  });

  final String title;
  final String value;
  final StatTone tone;
  final Widget? badge;
  final bool forceLargeValue;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = switch (tone) {
      StatTone.primary => scheme.primary,
      StatTone.warning => scheme.tertiary,
      StatTone.success => scheme.secondary,
    };
    final isCompact = badge != null && !forceLargeValue;
    return Container(
      width: (MediaQuery.of(context).size.width - 44) / 2,
      padding: EdgeInsets.all(isCompact ? 14 : 18),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.labelLarge,
              ),
              SizedBox(height: isCompact ? 6 : 8),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: (isCompact
                        ? Theme.of(context).textTheme.titleMedium
                        : Theme.of(context).textTheme.titleLarge)
                    ?.copyWith(color: color),
              ),
            ],
          ),
          if (badge != null)
            Positioned(
              top: 0,
              right: 0,
              child: badge!,
            ),
        ],
      ),
    );
  }
}

class _IncomeSelectorCard extends StatelessWidget {
  const _IncomeSelectorCard({
    required this.income,
    required this.total,
    required this.currencySymbol,
    required this.onTap,
  });

  final Income income;
  final double total;
  final String currencySymbol;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: scheme.primaryContainer,
                child: const Icon(Icons.account_balance_wallet_outlined),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Renda atual',
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      income.name,
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}

class _PeriodSelector extends StatelessWidget {
  const _PeriodSelector({
    required this.label,
    required this.onPrevious,
    required this.onNext,
  });

  final String label;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          onPressed: onPrevious,
          icon: const Icon(Icons.chevron_left),
        ),
        Expanded(
          child: Center(
            child: Text(
              label,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
        ),
        IconButton(
          onPressed: onNext,
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    );
  }
}

enum _HomeSection { dashboard, expenses, limits }

class _QuickMenu extends StatelessWidget {
  const _QuickMenu({
    required this.section,
    required this.onChanged,
    required this.items,
  });

  final _HomeSection section;
  final ValueChanged<_HomeSection> onChanged;
  final List<_QuickMenuItem> items;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final item in items)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: _QuickMenuButton(
                title: item.title,
                icon: item.icon,
                isActive: section == item.section,
                onTap: () => onChanged(item.section),
              ),
            ),
          ),
      ],
    );
  }
}

class _QuickMenuItem {
  const _QuickMenuItem({
    required this.section,
    required this.title,
    required this.icon,
  });

  final _HomeSection section;
  final String title;
  final Widget icon;
}

class _QuickMenuButton extends StatelessWidget {
  const _QuickMenuButton({
    required this.title,
    required this.icon,
    required this.isActive,
    required this.onTap,
  });

  final String title;
  final Widget icon;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final bg = isActive ? scheme.primaryContainer : scheme.surfaceContainerHighest;
    final fg = isActive ? scheme.onPrimaryContainer : scheme.onSurface;
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        height: 84,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconTheme(
              data: IconThemeData(color: fg),
              child: icon,
            ),
            const SizedBox(height: 6),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context)
                  .textTheme
                  .labelMedium
                  ?.copyWith(color: fg),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashboardSection extends StatelessWidget {
  const _DashboardSection({
    required this.sections,
    required this.dailyExpenses,
    required this.categoryTotals,
    required this.categories,
    required this.totalExpenses,
    required this.selectedIncome,
    required this.currencySymbol,
    required this.chartOrder,
    required this.chartVisible,
    required this.expenses,
    required this.establishments,
  });

  final List<_CategorySlice> sections;
  final List<_DailyExpenseData> dailyExpenses;
  final Map<String, double> categoryTotals;
  final List<Category> categories;
  final double totalExpenses;
  final Income selectedIncome;
  final String currencySymbol;
  final List<String> chartOrder;
  final List<String> chartVisible;
  final List<Expense> expenses;
  final List<Establishment> establishments;

  @override
  Widget build(BuildContext context) {
    final visible = chartVisible.toSet();
    final chartCards = <String, Widget>{
      'categoryShare': _ChartCard(
        title: 'Gastos por categoria',
        child: sections.isEmpty
            ? const Center(child: Text('Sem gastos ainda.'))
            : SfCircularChart(
                legend: const Legend(
                  isVisible: true,
                  overflowMode: LegendItemOverflowMode.wrap,
                ),
                series: <DoughnutSeries<_CategorySlice, String>>[
                  DoughnutSeries<_CategorySlice, String>(
                    dataSource: sections,
                    xValueMapper: (data, _) => data.label,
                    yValueMapper: (data, _) => data.value,
                    pointColorMapper: (data, _) => data.color,
                    innerRadius: '60%',
                    dataLabelMapper: (data, _) =>
                        '${data.label} ${(data.percent * 100).toStringAsFixed(0)}%',
                    dataLabelSettings: const DataLabelSettings(
                      isVisible: true,
                      labelPosition: ChartDataLabelPosition.outside,
                    ),
                  ),
                ],
              ),
      ),
      'dailyExpenses': _ChartCard(
        title: 'Gastos por dia',
        child: dailyExpenses.isEmpty
            ? const Center(child: Text('Sem gastos no período.'))
            : SfCartesianChart(
                primaryXAxis: CategoryAxis(),
                primaryYAxis: NumericAxis(
                  majorGridLines: const MajorGridLines(width: 0),
                ),
                series: <ColumnSeries<_DailyExpenseData, String>>[
                  ColumnSeries<_DailyExpenseData, String>(
                    dataSource: dailyExpenses,
                    xValueMapper: (data, _) => data.label,
                    yValueMapper: (data, _) => data.total,
                    borderRadius: const BorderRadius.all(
                      Radius.circular(12),
                    ),
                    gradient: LinearGradient(
                      colors: [
                        Theme.of(context).colorScheme.primary,
                        Theme.of(context).colorScheme.primaryContainer,
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                ],
              ),
      ),
      'cumulative': _ChartCard(
        title: 'Acumulado no período',
        child: _buildCumulativeChart(context),
      ),
      'weekday': _ChartCard(
        title: 'Gastos por dia da semana',
        child: _buildWeekdayChart(context),
      ),
      'topCategories': _ChartCard(
        title: 'Top categorias',
        child: _buildTopCategoriesChart(context),
      ),
      'topEstablishments': _ChartCard(
        title: 'Top estabelecimentos',
        child: _buildTopEstablishmentsChart(context),
      ),
    };

    final ordered = [
      for (final id in chartOrder)
        if (visible.contains(id) && chartCards.containsKey(id)) id
    ];

    return Column(
      children: [
        if (ordered.isEmpty)
          const Text('Nenhum gráfico selecionado.')
        else
          for (var i = 0; i < ordered.length; i++) ...[
            chartCards[ordered[i]]!
                .animate()
                .fadeIn(duration: 350.ms, delay: (i * 60).ms)
                .slideY(begin: 0.06),
            if (i != ordered.length - 1) const SizedBox(height: 20),
          ],
      ],
    );
  }

  Widget _buildCumulativeChart(BuildContext context) {
    final data = _cumulativeExpenses(expenses);
    if (data.isEmpty) {
      return const Center(child: Text('Sem gastos no período.'));
    }
    return SfCartesianChart(
      primaryXAxis: CategoryAxis(),
      primaryYAxis: NumericAxis(
        majorGridLines: const MajorGridLines(width: 0),
      ),
      series: <SplineSeries<_CumulativeExpenseData, String>>[
        SplineSeries<_CumulativeExpenseData, String>(
          dataSource: data,
          xValueMapper: (item, _) => item.label,
          yValueMapper: (item, _) => item.total,
          color: Theme.of(context).colorScheme.tertiary,
          width: 3,
          markerSettings: const MarkerSettings(isVisible: true),
        ),
      ],
    );
  }

  Widget _buildWeekdayChart(BuildContext context) {
    final data = _weekdayExpenses(expenses);
    if (data.isEmpty) {
      return const Center(child: Text('Sem gastos no período.'));
    }
    return SfCartesianChart(
      primaryXAxis: CategoryAxis(),
      primaryYAxis: NumericAxis(
        majorGridLines: const MajorGridLines(width: 0),
      ),
      series: <ColumnSeries<_WeekdayExpenseData, String>>[
        ColumnSeries<_WeekdayExpenseData, String>(
          dataSource: data,
          xValueMapper: (item, _) => item.label,
          yValueMapper: (item, _) => item.total,
          borderRadius: const BorderRadius.all(Radius.circular(10)),
          color: Theme.of(context).colorScheme.secondary,
        ),
      ],
    );
  }

  Widget _buildTopCategoriesChart(BuildContext context) {
    final data = _topCategoryChartData(categoryTotals, categories);
    if (data.isEmpty) {
      return const Center(child: Text('Sem gastos para comparar.'));
    }
    return SfCartesianChart(
      primaryXAxis: CategoryAxis(),
      primaryYAxis: NumericAxis(
        majorGridLines: const MajorGridLines(width: 0),
      ),
      series: <BarSeries<_TopCategoryData, String>>[
        BarSeries<_TopCategoryData, String>(
          dataSource: data,
          xValueMapper: (item, _) => item.label,
          yValueMapper: (item, _) => item.total,
          pointColorMapper: (item, _) => item.color,
          borderRadius: const BorderRadius.all(Radius.circular(10)),
        ),
      ],
    );
  }

  Widget _buildTopEstablishmentsChart(BuildContext context) {
    final data = _topEstablishmentsData(expenses, establishments);
    if (data.isEmpty) {
      return const Center(child: Text('Sem gastos com estabelecimentos.'));
    }
    return SfCartesianChart(
      primaryXAxis: CategoryAxis(),
      primaryYAxis: NumericAxis(
        majorGridLines: const MajorGridLines(width: 0),
      ),
      series: <BarSeries<_TopEstablishmentData, String>>[
        BarSeries<_TopEstablishmentData, String>(
          dataSource: data,
          xValueMapper: (item, _) => item.label,
          yValueMapper: (item, _) => item.total,
          borderRadius: const BorderRadius.all(Radius.circular(10)),
          color: Theme.of(context).colorScheme.primary,
        ),
      ],
    );
  }
}

class _LimitsInfoSection extends StatelessWidget {
  const _LimitsInfoSection({
    required this.incomeLimits,
    required this.categories,
    required this.totalExpenses,
    required this.categoryTotals,
    required this.selectedIncome,
    required this.currencySymbol,
  });

  final List<Limit> incomeLimits;
  final List<Category> categories;
  final double totalExpenses;
  final Map<String, double> categoryTotals;
  final Income selectedIncome;
  final String currencySymbol;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (incomeLimits.isEmpty)
              const Text('Nenhum limite configurado.')
            else
              ...incomeLimits.map(
                (limit) {
                  final spent = limit.categoryId == null
                      ? totalExpenses
                      : (categoryTotals[limit.categoryId] ?? 0);
                  final label = limit.categoryId == null
                      ? 'Limite geral'
                      : _categoryNameById(categories, limit.categoryId) ??
                          'Categoria removida';
                  final isExceeded = spent > limit.amount;
                  final remaining = limit.amount - spent;
                  
                  return _LimitUsageRow(
                    label: label,
                    spent: spent,
                    limit: limit.amount,
                    remaining: remaining,
                    currencySymbol: currencySymbol,
                    daysRemaining: _daysToReset(
                      limit,
                      selectedIncome.resetDay,
                    ),
                    limitColor: isExceeded 
                        ? Theme.of(context).colorScheme.error 
                        : Color(limit.color),
                  ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.05);
                },
              ),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 800.ms).slideY(begin: 0.1);
  }
}

class _ExpensesSection extends ConsumerWidget {
  const _ExpensesSection({
    required this.expenses,
    required this.categories,
    required this.incomes,
    required this.currencySymbol,
  });

  final List<Expense> expenses;
  final List<Category> categories;
  final List<Income> incomes;
  final String currencySymbol;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (expenses.isEmpty) {
      return const Text('Sem gastos para este período.');
    }
    return Column(
      children: [
        for (final expense in expenses)
          Card(
            child: ListTile(
              title: Text(
                Formatters.currency(
                  expense.amount,
                  symbol: currencySymbol,
                ),
              ),
              subtitle: Text(
                '${Formatters.dayLabel(expense.date)} · ${_categoryNameById(categories, expense.categoryId) ?? 'Categoria'}',
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: () async {
                      final updated = await showEditExpenseModal(
                        context: context,
                        expense: expense,
                        incomes: incomes,
                        categories: categories,
                        establishments: ref.read(establishmentsProvider),
                        keywords: ref.read(keywordsProvider),
                        currencySymbol: currencySymbol,
                        onDelete: () {
                            final originalId = expense.id.split('|').first;
                            ref.read(expensesProvider.notifier).remove(originalId);
                          },
                        );
                        if (updated != null) {
                          final originalId = expense.id.split('|').first;
                          ref.read(expensesProvider.notifier).update(updated.copyWith(id: originalId));
                        }
                        },
                        tooltip: 'Editar gasto',
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () async {
                            final isRecurring = expense.isRecurring;
                            final confirm = await showDialog<bool>(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: Text(isRecurring
                                    ? 'Excluir gasto recorrente'
                                    : 'Excluir gasto'),
                                content: Text(isRecurring
                                    ? 'Este é um gasto recorrente. Ao excluir, todas as ocorrências deste gasto (passadas e futuras) serão removidas permanentemente. Deseja continuar?'
                                    : 'Tem certeza que deseja excluir este gasto?'),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.of(context).pop(false),
                                    child: const Text('Cancelar'),
                                  ),
                                  TextButton(
                                    onPressed: () => Navigator.of(context).pop(true),
                                    style: TextButton.styleFrom(
                                      foregroundColor:
                                          Theme.of(context).colorScheme.error,
                                    ),
                                    child: const Text('Excluir'),
                                  ),
                                ],
                              ),
                            );
                        if (confirm == true) {
                          final originalId = expense.id.split('|').first;
                          ref.read(expensesProvider.notifier).remove(originalId);
                        }
                        },                    tooltip: 'Excluir gasto',
                    color: Theme.of(context).colorScheme.error,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _HomeDayHeader extends StatelessWidget {
  const _HomeDayHeader({required this.day});

  final DateTime day;

  @override
  Widget build(BuildContext context) {
    final weekday = _weekdayLabel(day);
    final monthLabel = _monthShortLabel(day);
    return Card(
      child: SizedBox(
        width: (MediaQuery.of(context).size.width - 44) / 2,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Stack(
            children: [
              Align(
                alignment: Alignment.center,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${day.day}',
                      style: Theme.of(context)
                          .textTheme
                          .displayLarge
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(width: 8),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Text(
                        weekday,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                top: 0,
                right: 0,
                child: Text(
                  monthLabel,
                  style: Theme.of(context)
                      .textTheme
                      .labelMedium
                      ?.copyWith(
                        color:
                            Theme.of(context).colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _weekdayLabel(DateTime date) {
  final format = DateFormat('EEEE', 'pt_BR');
  return format.format(date).toLowerCase();
}

String _periodLabel(DashboardPeriod period) {
  final format = DateFormat('dd MMM', 'pt_BR');
  final start = format.format(period.start);
  final end = format.format(period.end);
  return '$start - $end';
}

String _monthShortLabel(DateTime date) {
  final format = DateFormat('MMM', 'pt_BR');
  return format.format(date).toUpperCase();
}

String? _categoryNameById(List<Category> categories, String? id) {
  if (id == null) return null;
  for (final category in categories) {
    if (category.id == id) return category.name;
  }
  return null;
}

class _ChartCard extends StatelessWidget {
  const _ChartCard({
    required this.title,
    required this.child,
  });

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            SizedBox(height: 220, child: child),
          ],
        ),
      ),
    );
  }
}

class _CumulativeExpenseData {
  const _CumulativeExpenseData({required this.label, required this.total});

  final String label;
  final double total;
}

class _WeekdayExpenseData {
  const _WeekdayExpenseData({required this.label, required this.total});

  final String label;
  final double total;
}

class _TopCategoryData {
  const _TopCategoryData({
    required this.label,
    required this.total,
    required this.color,
  });

  final String label;
  final double total;
  final Color color;
}

class _TopEstablishmentData {
  const _TopEstablishmentData({
    required this.label,
    required this.total,
  });

  final String label;
  final double total;
}

List<_CumulativeExpenseData> _cumulativeExpenses(List<Expense> expenses) {
  if (expenses.isEmpty) return const [];
  final sorted = [...expenses]..sort((a, b) => a.date.compareTo(b.date));
  final totalsByDate = <DateTime, double>{};
  for (final expense in sorted) {
    final date = DateTime(expense.date.year, expense.date.month, expense.date.day);
    totalsByDate.update(date, (value) => value + expense.amount,
        ifAbsent: () => expense.amount);
  }
  final entries = totalsByDate.entries.toList(growable: false)
    ..sort((a, b) => a.key.compareTo(b.key));
  var running = 0.0;
  return [
    for (final entry in entries)
      _CumulativeExpenseData(
        label: Formatters.shortDayLabel(entry.key),
        total: (running += entry.value),
      ),
  ];
}

List<_WeekdayExpenseData> _weekdayExpenses(List<Expense> expenses) {
  if (expenses.isEmpty) return const [];
  final totals = <int, double>{};
  for (final expense in expenses) {
    totals.update(expense.date.weekday, (value) => value + expense.amount,
        ifAbsent: () => expense.amount);
  }
  return [
    for (final weekday in List.generate(7, (i) => i + 1))
      _WeekdayExpenseData(
        label: _weekdayShortLabel(weekday),
        total: totals[weekday] ?? 0,
      ),
  ];
}

List<_TopCategoryData> _topCategoryChartData(
  Map<String, double> categoryTotals,
  List<Category> categories,
) {
  if (categoryTotals.isEmpty || categories.isEmpty) return const [];
  final byId = {for (final item in categories) item.id: item};
  final entries = categoryTotals.entries.toList(growable: false);
  entries.sort((a, b) => b.value.compareTo(a.value));
  final top = entries.take(5).toList(growable: false);
  return [
    for (final entry in top)
      _TopCategoryData(
        label: byId[entry.key]?.name ?? 'Categoria',
        total: entry.value,
        color: Color(byId[entry.key]?.color ?? categories.first.color),
      ),
  ];
}

List<_TopEstablishmentData> _topEstablishmentsData(
  List<Expense> expenses,
  List<Establishment> establishments,
) {
  final names = {
    for (final item in establishments) item.id: item.name,
  };
  final totals = <String, double>{};
  for (final expense in expenses) {
    final id = expense.establishmentId;
    if (id == null) continue;
    totals.update(id, (value) => value + expense.amount,
        ifAbsent: () => expense.amount);
  }
  if (totals.isEmpty) return const [];
  final entries = totals.entries.toList(growable: false)
    ..sort((a, b) => b.value.compareTo(a.value));
  final top = entries.take(5);
  return [
    for (final entry in top)
      _TopEstablishmentData(
        label: names[entry.key] ?? 'Estabelecimento',
        total: entry.value,
      ),
  ];
}

String _weekdayShortLabel(int weekday) {
  return switch (weekday) {
    DateTime.monday => 'Seg',
    DateTime.tuesday => 'Ter',
    DateTime.wednesday => 'Qua',
    DateTime.thursday => 'Qui',
    DateTime.friday => 'Sex',
    DateTime.saturday => 'Sáb',
    DateTime.sunday => 'Dom',
    _ => 'Seg',
  };
}

class _LimitUsageRow extends StatelessWidget {
  const _LimitUsageRow({
    required this.label,
    required this.spent,
    required this.limit,
    required this.remaining,
    required this.currencySymbol,
    required this.daysRemaining,
    required this.limitColor,
  });

  final String label;
  final double spent;
  final double limit;
  final double remaining;
  final String currencySymbol;
  final int daysRemaining;
  final Color limitColor;

  @override
  Widget build(BuildContext context) {
    var percent = limit == 0 ? 0.0 : spent / limit;
    if (percent < 0) percent = 0.0;
    if (percent > 1) percent = 1.0;
    final scheme = Theme.of(context).colorScheme;
    final indicatorColor = limitColor;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: indicatorColor.withOpacity(0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
              _ResetTag(daysRemaining: daysRemaining, color: limitColor),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            Formatters.currency(remaining, symbol: currencySymbol),
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: remaining < 0 ? scheme.error : indicatorColor,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            remaining < 0 ? 'valor excedente' : 'restante disponível',
            style: Theme.of(context)
                .textTheme
                .labelMedium
                ?.copyWith(
                  color: remaining < 0 ? scheme.error : scheme.onSurfaceVariant,
                  fontWeight: remaining < 0 ? FontWeight.bold : null,
                ),
          ),
          const SizedBox(height: 10),
          LinearProgressIndicator(
            value: percent,
            minHeight: 8,
            backgroundColor: scheme.surfaceContainerLow,
            valueColor: AlwaysStoppedAnimation(indicatorColor),
            borderRadius: BorderRadius.circular(999),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${Formatters.currency(spent, symbol: currencySymbol)} gasto',
                style: Theme.of(context).textTheme.labelMedium,
              ),
              Text(
                '${Formatters.currency(limit, symbol: currencySymbol)} limite',
                style: Theme.of(context).textTheme.labelMedium,
              ),
            ],
          ),
        ],
      ),
    );
  }
}


int _daysToReset(Limit limit, int incomeResetDay) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  
  if (limit.period == 'Semanal') {
    final targetWeekday = limit.resetWeekday ?? DateTime.monday;
    var diff = targetWeekday - now.weekday;
    if (diff < 0) diff += 7;
    // Se hoje é o dia de reset, retorna 7 (próxima semana)
    return diff == 0 ? 7 : diff;
  }
  
  if (limit.period == 'Personalizado') {
    final interval = limit.intervalDays ?? 0;
    if (interval <= 0) return 0;
    final startAt = DateTime(
      limit.startAt.year,
      limit.startAt.month,
      limit.startAt.day,
    );
    if (today.isBefore(startAt)) {
      return startAt.difference(today).inDays;
    }
    var next = startAt;
    while (!next.isAfter(today)) {
      next = next.add(Duration(days: interval));
    }
    return next.difference(today).inDays;
  }
  
  // Período Mensal
  final resetDay = limit.resetOnIncomeDate
      ? incomeResetDay
      : (limit.resetDay ?? incomeResetDay);
  final lastDayOfMonth = DateTime(now.year, now.month + 1, 0).day;
  final safeDay = resetDay.clamp(1, lastDayOfMonth);
  var target = DateTime(now.year, now.month, safeDay);
  
    // Se o dia de reset já passou ou é hoje, calcula para o próximo mês
    if (target.compareTo(today) <= 0) {
      final nextMonthLast = DateTime(now.year, now.month + 2, 0).day;
      final nextSafeDay = resetDay.clamp(1, nextMonthLast);
      target = DateTime(now.year, now.month + 1, nextSafeDay);
    }
  
  return target.difference(today).inDays;
}

class _ResetTag extends StatelessWidget {
  const _ResetTag({
    required this.daysRemaining,
    required this.color,
  });

  final int daysRemaining;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final badgeColor = daysRemaining <= 3
        ? Colors.redAccent
        : daysRemaining <= 7
            ? Colors.amber
            : color;
    final bg = badgeColor.withOpacity(0.12);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        '$daysRemaining dias',
        style: Theme.of(context)
            .textTheme
            .labelSmall
            ?.copyWith(color: badgeColor),
      ),
    );
  }
}

Widget? _buildIncomeResetBadge(
  BuildContext context,
  Income income,
  DashboardPeriod selectedPeriod,
) {
  final now = DateTime.now();
  if (!selectedPeriod.contains(now)) return null;
  final daysRemaining = _daysToIncomeReset(income, now);
  return _ResetTag(
    daysRemaining: daysRemaining,
    color: Theme.of(context).colorScheme.primary,
  );
}

int _daysToIncomeReset(Income income, DateTime month) {
  final now = DateTime.now();
  final resetDay = income.resetDayForMonth(month);
  final lastDayOfMonth = DateTime(now.year, now.month + 1, 0).day;
  final safeDay = resetDay.clamp(1, lastDayOfMonth);
  var target = DateTime(now.year, now.month, safeDay);
  if (!target.isAfter(DateTime(now.year, now.month, now.day))) {
    final nextMonthLast = DateTime(now.year, now.month + 2, 0).day;
    final nextSafeDay = resetDay.clamp(1, nextMonthLast);
    target = DateTime(now.year, now.month + 1, nextSafeDay);
  }
  return target.difference(DateTime(now.year, now.month, now.day)).inDays;
}

class _CategorySlice {
  const _CategorySlice({
    required this.label,
    required this.value,
    required this.color,
    required this.percent,
  });

  final String label;
  final double value;
  final Color color;
  final double percent;
}

class _DailyExpenseData {
  const _DailyExpenseData({
    required this.label,
    required this.total,
  });

  final String label;
  final double total;
}
