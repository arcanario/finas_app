import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../core/utils/formatters.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/utils/snackbars.dart';
import '../../../shared/widgets/centered_modal.dart';
import '../../incomes/data/income_repository.dart';
import '../../incomes/domain/income.dart';
import '../../settings/data/settings_repository.dart';

class IncomesPage extends ConsumerStatefulWidget {
  const IncomesPage({super.key});

  @override
  ConsumerState<IncomesPage> createState() => _IncomesPageState();
}

class _IncomesPageState extends ConsumerState<IncomesPage> {
  final _nameController = TextEditingController();
  final _amountController = TextEditingController();
  int _resetDay = DateTime.now().day;
  String _resetRule = 'custom';

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final incomes = ref.watch(incomesProvider);
    final settings = ref.watch(settingsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Rendas')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Nova renda',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _nameController,
                    decoration: const InputDecoration(labelText: 'Nome'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _amountController,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [
                      FilteringTextInputFormatter.deny(RegExp('-')),
                    ],
                    decoration: InputDecoration(
                      labelText: 'Valor mensal',
                      prefixText: '${settings.currencySymbol} ',
                    ),
                  ),
                  const SizedBox(height: 12),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Data de reset'),
                    subtitle: Text(_resetRuleLabel(_resetRule, _resetDay)),
                    trailing: IconButton(
                      icon: const PhosphorIcon(
                        PhosphorIconsBold.calendarBlank,
                        size: 22,
                        semanticLabel: 'Calendário',
                      ),
                      onPressed: () async {
                        if (_resetRule != 'custom') return;
                        final picked = await showDatePicker(
                          context: context,
                          firstDate: DateTime(DateTime.now().year - 1),
                          lastDate: DateTime(DateTime.now().year + 1),
                          initialDate: DateTime(
                            DateTime.now().year,
                            DateTime.now().month,
                            _resetDay,
                          ),
                        );
                        if (picked != null) {
                          setState(() => _resetDay = picked.day);
                        }
                      },
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      ChoiceChip(
                        label: const Text('Personalizado'),
                        selected: _resetRule == 'custom',
                        onSelected: (_) =>
                            setState(() => _resetRule = 'custom'),
                      ),
                      ChoiceChip(
                        label: const Text('1º dia útil'),
                        selected: _resetRule == 'firstBusiness',
                        onSelected: (_) =>
                            setState(() => _resetRule = 'firstBusiness'),
                      ),
                      ChoiceChip(
                        label: const Text('5º dia útil'),
                        selected: _resetRule == 'fifthBusiness',
                        onSelected: (_) =>
                            setState(() => _resetRule = 'fifthBusiness'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () async {
                      final name = _nameController.text.trim();
                      if (name.isEmpty) return;
                      final amount = double.tryParse(
                        _amountController.text.replaceAll(',', '.'),
                      );
                      if (amount == null || amount <= 0) return;
                      final resetDay = _resolveResetDay(_resetRule, _resetDay);
                      ref.read(incomesProvider.notifier).add(
                            name: name,
                            amount: amount,
                            resetDay: resetDay,
                            resetRule: _resetRule,
                          );
                      if (settings.enableHaptics) await Haptics.light();
                      if (!mounted) return;
                      AppSnackBars.show(
                        context,
                        message: 'Renda criada.',
                      );
                      _nameController.clear();
                      _amountController.clear();
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (!mounted) return;
                        context.go('/');
                      });
                    },
                    child: const Text('Salvar renda'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Minhas rendas',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          ...incomes.map(
            (income) => Card(
              child: ListTile(
                title: Text(income.name),
                subtitle: Text(
                  '${Formatters.currency(income.amount, symbol: settings.currencySymbol)} · reset dia ${income.resetDay}',
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit_outlined),
                      onPressed: () => _showEditIncome(
                        context,
                        income,
                        settings.currencySymbol,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => ref
                          .read(incomesProvider.notifier)
                          .remove(income.id),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showEditIncome(
    BuildContext context,
    Income income,
    String currencySymbol,
  ) async {
    final nameController = TextEditingController(text: income.name);
    final amountController = TextEditingController(
      text: income.amount.toStringAsFixed(2),
    );
    var resetDay = income.resetDay;
    var resetRule = income.resetRule;
    final draft = await showCenteredModal<_IncomeDraft>(
      context: context,
      title: 'Editar renda',
      child: StatefulBuilder(
        builder: (context, setDialogState) => SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Theme.of(context)
                        .colorScheme
                        .outline
                        .withOpacity(0.2),
                  ),
                ),
                child: Text(
                  'Alterações de valor e reset valem para o mês atual e os próximos. '
                  'Meses anteriores não são alterados (apenas o nome).',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: Theme.of(context)
                            .colorScheme
                            .onSurfaceVariant,
                      ),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Nome'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: amountController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.deny(RegExp('-')),
                ],
                style: Theme.of(context)
                    .textTheme
                    .headlineMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
                decoration: InputDecoration(
                  labelText: 'Valor mensal',
                  prefixText: '$currencySymbol ',
                ),
              ),
              const SizedBox(height: 12),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Data de reset'),
                subtitle: Text(_resetRuleLabel(resetRule, resetDay)),
                trailing: IconButton(
                  icon: const PhosphorIcon(
                    PhosphorIconsBold.calendarBlank,
                    size: 22,
                    semanticLabel: 'Calendário',
                  ),
                  onPressed: () async {
                    if (resetRule != 'custom') return;
                    final picked = await showDatePicker(
                      context: context,
                      firstDate: DateTime(DateTime.now().year - 1),
                      lastDate: DateTime(DateTime.now().year + 1),
                      initialDate: DateTime(
                        DateTime.now().year,
                        DateTime.now().month,
                        resetDay,
                      ),
                    );
                    if (picked != null && context.mounted) {
                      setDialogState(() => resetDay = picked.day);
                    }
                  },
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('Personalizado'),
                    selected: resetRule == 'custom',
                    onSelected: (_) =>
                        setDialogState(() => resetRule = 'custom'),
                  ),
                  ChoiceChip(
                    label: const Text('1º dia útil'),
                    selected: resetRule == 'firstBusiness',
                    onSelected: (_) =>
                        setDialogState(() => resetRule = 'firstBusiness'),
                  ),
                  ChoiceChip(
                    label: const Text('5º dia útil'),
                    selected: resetRule == 'fifthBusiness',
                    onSelected: (_) =>
                        setDialogState(() => resetRule = 'fifthBusiness'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Voltar'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: () {
                        final name = nameController.text.trim();
                        final amount = double.tryParse(
                          amountController.text.replaceAll(',', '.'),
                        );
                        if (name.isEmpty || amount == null || amount <= 0) {
                          return;
                        }
                        final resolvedReset =
                            _resolveResetDay(resetRule, resetDay);
                        Navigator.of(context).pop(
                          _IncomeDraft(
                            name: name,
                            amount: amount,
                            resetDay: resolvedReset,
                            resetRule: resetRule,
                          ),
                        );
                      },
                      child: const Text('Salvar alterações'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    if (!mounted || draft == null) return;
    final updated = income.copyWith(
      name: draft.name,
      amount: draft.amount,
      resetDay: draft.resetDay,
      resetRule: draft.resetRule,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(incomesProvider.notifier).update(updated);
      AppSnackBars.show(
        this.context,
        message: 'Renda atualizada.',
      );
    });
  }
}

class _IncomeDraft {
  const _IncomeDraft({
    required this.name,
    required this.amount,
    required this.resetDay,
    required this.resetRule,
  });

  final String name;
  final double amount;
  final int resetDay;
  final String resetRule;
}

String _resetRuleLabel(String rule, int day) {
  return switch (rule) {
    'firstBusiness' => '1º dia útil',
    'fifthBusiness' => '5º dia útil',
    _ => 'Dia $day de cada mês',
  };
}

int _resolveResetDay(String rule, int fallbackDay) {
  if (rule == 'custom') return fallbackDay;
  final now = DateTime.now();
  return _businessDayForMonth(
    now.year,
    now.month,
    rule == 'firstBusiness' ? 1 : 5,
  );
}

int _businessDayForMonth(int year, int month, int ordinal) {
  var day = 1;
  var count = 0;
  while (day <= 31) {
    final date = DateTime(year, month, day);
    if (date.month != month) break;
    final isBusiness =
        date.weekday != DateTime.saturday && date.weekday != DateTime.sunday;
    if (isBusiness) {
      count += 1;
      if (count == ordinal) return day;
    }
    day += 1;
  }
  return 1;
}
