import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../core/utils/formatters.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/utils/snackbars.dart';
import '../../categories/data/category_repository.dart';
import '../../incomes/data/income_repository.dart';
import '../../incomes/domain/income.dart';
import '../../limits/data/limit_repository.dart';
import '../../settings/data/settings_repository.dart';
import '../../../shared/widgets/app_select.dart';
import '../../../shared/widgets/centered_modal.dart';

class AddLimitPage extends ConsumerStatefulWidget {
  const AddLimitPage({super.key});

  @override
  ConsumerState<AddLimitPage> createState() => _AddLimitPageState();
}

class _AddLimitPageState extends ConsumerState<AddLimitPage> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _intervalController = TextEditingController();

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

  Future<String?> _showIncomePickerSheet(
    BuildContext context,
    List<Income> incomes,
    String selectedId,
  ) async {
    return await showCenteredModal<String>(
      context: context,
      title: 'Selecionar renda',
      child: ListView(
        shrinkWrap: true,
        children: [
          for (final income in incomes)
            ListTile(
              title: Text(income.name),
              trailing: income.id == selectedId
                  ? const Icon(Icons.check, color: Colors.blue)
                  : null,
              onTap: () => Navigator.of(context).pop(income.id),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final incomes = ref.watch(incomesProvider);
    final categories = ref.watch(categoriesProvider);
    final settings = ref.watch(settingsProvider);

    if (incomes.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Adicionar limite')),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text('Cadastre uma renda primeiro.'),
          ),
        ),
      );
    }

    _incomeId ??= settings.selectedIncomeId ?? incomes.first.id;
    final selectedIncome = incomes.firstWhere(
      (income) => income.id == _incomeId,
      orElse: () => incomes.first,
    );
    _resetDay ??= selectedIncome.resetDay;

    return Scaffold(
      appBar: AppBar(title: const Text('Adicionar limite')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              children: [
                Expanded(
                  child: AspectRatio(
                    aspectRatio: 1.8,
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Valor',
                              style: Theme.of(context).textTheme.labelLarge,
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _amountController,
                              keyboardType: const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              inputFormatters: [
                                FilteringTextInputFormatter.deny(RegExp('-')),
                              ],
                              decoration: InputDecoration(
                                hintText: '${settings.currencySymbol} 0,00',
                                border: InputBorder.none,
                              ),
                              style: Theme.of(context).textTheme.displaySmall,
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
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AspectRatio(
                    aspectRatio: 1.8,
                    child: Card(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () async {
                          final incomeId = await _showIncomePickerSheet(
                            context,
                            incomes,
                            _incomeId!,
                          );
                          if (incomeId != null) {
                            setState(() {
                              _incomeId = incomeId;
                              final newIncome = incomes.firstWhere(
                                (income) => income.id == incomeId,
                              );
                              _resetDay = newIncome.resetDay;
                            });
                          }
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Renda',
                                style: Theme.of(context).textTheme.labelLarge,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                selectedIncome.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineSmall
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                Formatters.currency(
                                  selectedIncome.amount,
                                  symbol: settings.currencySymbol,
                                ),
                                style: Theme.of(context)
                                    .textTheme
                                    .titleLarge
                                    ?.copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurfaceVariant,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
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
                    onSelected: (_) => setState(() => _selectedColor = color),
                    avatar: CircleAvatar(backgroundColor: Color(color)),
                  ),
              ],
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
                            firstDate: DateTime(DateTime.now().year - 1),
                            lastDate: DateTime(DateTime.now().year + 1),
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
            const SizedBox(height: 24),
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
                ref.read(limitsProvider.notifier).add(
                      incomeId: _incomeId!,
                      amount: amount,
                      period: _period,
                      categoryId: _categoryId,
                      color: _selectedColor,
                      isRecurring: _isRecurring,
                      startAt: startDate,
                      resetOnIncomeDate: _resetOnIncomeDate,
                      resetDay: _resetOnIncomeDate
                          ? null
                          : (_resetDay ?? selectedIncome.resetDay),
                      resetWeekday:
                          _period == 'Semanal' ? _resetWeekday : null,
                      intervalDays: intervalDays,
                    );
                if (settings.enableHaptics) {
                  await Haptics.light();
                }
                if (!mounted) return;
                AppSnackBars.show(
                  context,
                  message: 'Limite salvo.',
                );
                Navigator.of(context).pop();
              },
              child: const Text('Salvar limite'),
            ),
          ],
        ),
      ),
    );
  }
}
