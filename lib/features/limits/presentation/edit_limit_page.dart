import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../core/utils/formatters.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/utils/snackbars.dart';
import '../../categories/data/category_repository.dart';
import '../../incomes/data/income_repository.dart';
import '../../limits/data/limit_repository.dart';
import '../../limits/domain/limit.dart';
import '../../settings/data/settings_repository.dart';
import '../../../shared/widgets/app_select.dart';

class EditLimitPage extends ConsumerStatefulWidget {
  const EditLimitPage({super.key, required this.limitId});

  final String limitId;

  @override
  ConsumerState<EditLimitPage> createState() => _EditLimitPageState();
}

class _EditLimitPageState extends ConsumerState<EditLimitPage> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _intervalController = TextEditingController();
  bool _didLoad = false;

  String? _incomeId;
  String? _categoryId;
  String _period = 'Mensal';
  bool _resetOnIncomeDate = true;
  int? _resetDay;
  int _resetWeekday = DateTime.monday;
  bool _isRecurring = true;
  bool _startNow = true;
  DateTime _startAt = DateTime.now();
  int _selectedColor = 0xFF6AA7FF;
  bool _isActive = true;

  final _limitColors = const [
    0xFF6AA7FF,
    0xFF4FD1C5,
    0xFFF4B860,
    0xFFFF7A90,
    0xFF8A5BFF,
    0xFF2BD9C7,
    0xFF7AE582,
    0xFF6FE3FF,
    0xFFFFB74D,
    0xFFEF5350,
    0xFF64B5F6,
    0xFF9575CD,
    0xFF4DB6AC,
    0xFFAED581,
    0xFFFFD54F,
    0xFFBA68C8,
    0xFF4FC3F7,
    0xFF81C784,
    0xFFFF8A65,
    0xFF90A4AE,
  ];

  @override
  void dispose() {
    _amountController.dispose();
    _intervalController.dispose();
    super.dispose();
  }

  void _loadLimit(Limit limit) {
    if (_didLoad) return;
    _didLoad = true;
    _amountController.text = limit.amount.toStringAsFixed(2);
    _incomeId ??= limit.incomeId;
    _categoryId ??= limit.categoryId;
    _period = limit.period;
    _resetOnIncomeDate = limit.resetOnIncomeDate;
    _resetDay = limit.resetDay;
    _resetWeekday = limit.resetWeekday ?? DateTime.monday;
    _isRecurring = limit.isRecurring;
    _startAt = limit.startAt;
    _startNow = false;
    _selectedColor = limit.color;
    _isActive = limit.isActive;
    if (limit.intervalDays != null) {
      _intervalController.text = limit.intervalDays.toString();
    }
  }

  @override
  Widget build(BuildContext context) {
    final incomes = ref.watch(incomesProvider);
    final categories = ref.watch(categoriesProvider);
    final settings = ref.watch(settingsProvider);
    final limit = ref.watch(limitsProvider
        .select((limits) => limits.firstWhere((l) => l.id == widget.limitId)));

    if (incomes.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Editar limite')),
        body: const Center(child: Text('Cadastre uma renda primeiro.')),
      );
    }

    _loadLimit(limit);
    final selectedIncome = incomes.firstWhere(
      (income) => income.id == _incomeId,
      orElse: () => incomes.first,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Editar limite')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextFormField(
                      controller: _amountController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.deny(RegExp('-')),
                      ],
                      decoration: InputDecoration(
                        labelText: 'Valor',
                        prefixText: '${settings.currencySymbol} ',
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Informe o valor';
                        }
                        final parsed = double.tryParse(
                          value.replaceAll(',', '.'),
                        );
                        if (parsed == null || parsed <= 0) {
                          return 'Valor inválido';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    AppSelect<String>(
                      value: _incomeId,
                      items: [
                        for (final income in incomes)
                          DropdownMenuItem(
                            value: income.id,
                            child: Text(income.name),
                          ),
                      ],
                      onChanged: (value) => setState(() => _incomeId = value),
                      label: 'Renda',
                    ),
                    const SizedBox(height: 12),
                    AppSelect<String?>(
                      value: _categoryId,
                      items: [
                        const DropdownMenuItem<String?>(
                          value: null,
                          child: Text('Limite geral'),
                        ),
                        for (final category in categories)
                          DropdownMenuItem<String?>(
                            value: category.id,
                            child: Text(category.name),
                          ),
                      ],
                      onChanged: (value) => setState(() => _categoryId = value),
                      label: 'Categoria',
                    ),
                    const SizedBox(height: 12),
                    AppSelect<String>(
                      value: _period,
                      items: const [
                        DropdownMenuItem(value: 'Mensal', child: Text('Mensal')),
                        DropdownMenuItem(value: 'Semanal', child: Text('Semanal')),
                        DropdownMenuItem(
                          value: 'Personalizado',
                          child: Text('Personalizado'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) setState(() => _period = value);
                      },
                      label: 'Período',
                    ),
                    const SizedBox(height: 12),
                    CheckboxListTile(
                      value: _isRecurring,
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      title: const Text('Limite recorrente'),
                      onChanged: (value) {
                        setState(() {
                          _isRecurring = value ?? true;
                          if (_isRecurring) {
                            _startNow = true;
                            _startAt = DateTime.now();
                          }
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Cor do limite',
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final color in _limitColors)
                          ChoiceChip(
                            selected: _selectedColor == color,
                            label: const Text(''),
                            onSelected: (_) =>
                                setState(() => _selectedColor = color),
                            avatar: CircleAvatar(backgroundColor: Color(color)),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SwitchListTile(
                      value: _isActive,
                      title: const Text('Limite ativo'),
                      onChanged: (value) => setState(() => _isActive = value),
                    ),
                    const SizedBox(height: 12),
                    if (!_isRecurring) ...[
                      CheckboxListTile(
                        value: _startNow,
                        contentPadding: EdgeInsets.zero,
                        controlAffinity: ListTileControlAffinity.leading,
                        title: const Text('Começar agora'),
                        onChanged: (value) {
                          setState(() {
                            _startNow = value ?? true;
                            if (_startNow) _startAt = DateTime.now();
                          });
                        },
                      ),
                      if (!_startNow)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Data de início'),
                          subtitle: Text(Formatters.dayLabel(_startAt)),
                          trailing: IconButton(
                            icon: const PhosphorIcon(
                              PhosphorIconsBold.calendarBlank,
                              size: 22,
                              semanticLabel: 'Calendário',
                            ),
                            onPressed: () async {
                              final picked = await showDatePicker(
                                context: context,
                                firstDate: DateTime(DateTime.now().year - 1),
                                lastDate: DateTime(DateTime.now().year + 1),
                                initialDate: _startAt,
                              );
                              if (picked != null) {
                                setState(() => _startAt = picked);
                              }
                            },
                          ),
                        ),
                      const SizedBox(height: 12),
                    ],
                    if (_period == 'Mensal')
                      Column(
                        children: [
                          CheckboxListTile(
                            value: _resetOnIncomeDate,
                            contentPadding: EdgeInsets.zero,
                            controlAffinity: ListTileControlAffinity.leading,
                            title: const Text('Resetar na data da renda'),
                            onChanged: (value) {
                              setState(() {
                                _resetOnIncomeDate = value ?? true;
                              });
                            },
                          ),
                          if (!_resetOnIncomeDate)
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              title: const Text('Data de reset'),
                              subtitle: Text(
                                'Dia ${_resetDay ?? selectedIncome.resetDay} de cada mês',
                              ),
                              trailing: IconButton(
                                icon: const PhosphorIcon(
                                  PhosphorIconsBold.calendarBlank,
                                  size: 22,
                                  semanticLabel: 'Calendário',
                                ),
                                onPressed: () async {
                                  final picked = await showDatePicker(
                                    context: context,
                                    firstDate: DateTime(
                                      DateTime.now().year - 1,
                                    ),
                                    lastDate: DateTime(
                                      DateTime.now().year + 1,
                                    ),
                                    initialDate: DateTime(
                                      DateTime.now().year,
                                      DateTime.now().month,
                                      _resetDay ?? selectedIncome.resetDay,
                                    ),
                                  );
                                  if (picked != null) {
                                    setState(() => _resetDay = picked.day);
                                  }
                                },
                              ),
                            ),
                        ],
                      )
                    else if (_period == 'Semanal')
                      AppSelect<int>(
                        value: _resetWeekday,
                        items: const [
                          DropdownMenuItem(
                            value: DateTime.monday,
                            child: Text('Segunda'),
                          ),
                          DropdownMenuItem(
                            value: DateTime.tuesday,
                            child: Text('Terça'),
                          ),
                          DropdownMenuItem(
                            value: DateTime.wednesday,
                            child: Text('Quarta'),
                          ),
                          DropdownMenuItem(
                            value: DateTime.thursday,
                            child: Text('Quinta'),
                          ),
                          DropdownMenuItem(
                            value: DateTime.friday,
                            child: Text('Sexta'),
                          ),
                          DropdownMenuItem(
                            value: DateTime.saturday,
                            child: Text('Sábado'),
                          ),
                          DropdownMenuItem(
                            value: DateTime.sunday,
                            child: Text('Domingo'),
                          ),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _resetWeekday = value);
                          }
                        },
                        label: 'Dia da semana para reset',
                      )
                    else
                      TextFormField(
                        controller: _intervalController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.deny(RegExp('-')),
                        ],
                        decoration: const InputDecoration(
                          labelText: 'Intervalo em dias',
                        ),
                        validator: (value) {
                          if (_period != 'Personalizado') return null;
                          final parsed = int.tryParse(value ?? '');
                          if (parsed == null || parsed <= 0) {
                            return 'Informe um intervalo válido';
                          }
                          return null;
                        },
                      ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () async {
                        if (!(_formKey.currentState?.validate() ?? false)) {
                          return;
                        }
                        final amount = double.parse(
                          _amountController.text.replaceAll(',', '.'),
                        );
                        final startDate = _isRecurring
                            ? DateTime.now()
                            : (_startNow ? DateTime.now() : _startAt);
                        final intervalDays = _period == 'Personalizado'
                            ? int.tryParse(_intervalController.text)
                            : null;
                        final updated = limit.copyWith(
                          incomeId: _incomeId!,
                          categoryId: _categoryId,
                          amount: amount,
                          period: _period,
                          color: _selectedColor,
                          isRecurring: _isRecurring,
                          isActive: _isActive,
                          startAt: startDate,
                          resetOnIncomeDate: _resetOnIncomeDate,
                          resetDay: _resetOnIncomeDate
                              ? null
                              : (_resetDay ?? selectedIncome.resetDay),
                          resetWeekday:
                              _period == 'Semanal' ? _resetWeekday : null,
                          intervalDays: intervalDays,
                        );
                        ref.read(limitsProvider.notifier).update(updated);
                        if (settings.enableHaptics) await Haptics.light();
                        if (!mounted) return;
                        AppSnackBars.show(
                          context,
                          message: 'Limite atualizado.',
                        );
                        Navigator.of(context).pop();
                      },
                      child: const Text('Salvar alterações'),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: () {
                        ref.read(limitsProvider.notifier).remove(limit.id);
                        Navigator.of(context).pop();
                      },
                      child: const Text('Excluir limite'),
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
}
