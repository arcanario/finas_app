import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:group_button/group_button.dart';

import '../../../core/utils/formatters.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/utils/snackbars.dart';
import '../../categories/data/category_repository.dart';
import '../../categories/domain/category.dart';
import '../../establishments/data/establishment_repository.dart';
import '../../establishments/domain/establishment.dart';
import '../../expenses/data/expense_repository.dart';
import '../../expenses/domain/expense.dart';
import '../../dashboard/data/dashboard_repository.dart';
import '../../incomes/data/income_repository.dart';
import '../../keywords/data/keyword_repository.dart';
import '../../keywords/domain/keyword.dart';
import '../../incomes/domain/income.dart';
import '../../settings/data/settings_repository.dart';
import '../../../shared/widgets/app_select.dart';
import '../../../shared/widgets/centered_modal.dart';

class AddExpensePage extends ConsumerStatefulWidget {
  const AddExpensePage({super.key});

  @override
  ConsumerState<AddExpensePage> createState() => _AddExpensePageState();
}

class _AddExpensePageState extends ConsumerState<AddExpensePage>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  final _saveButtonKey = GlobalKey();

  String? _incomeId;
  String? _categoryId;
  String? _establishmentId;
  final Set<String> _keywordIds = {};
  DateTime _date = DateTime.now();
  bool _useCurrentDate = true;
  bool _isRecurring = false;
  bool _useIncomeDateForRecurrence = false;

  final _categoryColors = const [
    Color(0xFF1F8EF1),
    Color(0xFF8A5BFF),
    Color(0xFF34C759),
    Color(0xFFFF9F0A),
    Color(0xFFFF375F),
  ];

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _playMoneyAnimation() {
    final overlay = Overlay.of(context, rootOverlay: true);
    final renderBox =
        _saveButtonKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox == null) return;
    final overlayBox = overlay.context.findRenderObject() as RenderBox?;
    final overlayOffset = overlayBox?.localToGlobal(Offset.zero) ?? Offset.zero;
    final start = renderBox.localToGlobal(Offset.zero) - overlayOffset;
    final size = renderBox.size;
    final origin = Offset(start.dx + size.width / 2 - 14, start.dy);

    late OverlayEntry entry;
    final controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    final curved = CurvedAnimation(
      parent: controller,
      curve: Curves.easeOut,
    );

    final dxTween = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0, end: -20), weight: 50),
      TweenSequenceItem(tween: Tween(begin: -20, end: -40), weight: 50),
    ]);
    final dyTween = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0, end: -80), weight: 50),
      TweenSequenceItem(tween: Tween(begin: -80, end: -160), weight: 50),
    ]);
    final scaleTween = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1, end: 1.2), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 1.2, end: 0.8), weight: 50),
    ]);
    final rotateTween = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0, end: 0.17), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 0.17, end: -0.17), weight: 50),
    ]);
    final opacityTween = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1, end: 1), weight: 60),
      TweenSequenceItem(tween: Tween(begin: 1, end: 0), weight: 40),
    ]);

    entry = OverlayEntry(
      builder: (context) {
        return Positioned(
          left: origin.dx,
          top: origin.dy,
          child: IgnorePointer(
            child: AnimatedBuilder(
              animation: controller,
              builder: (context, child) {
                final t = curved.value;
                return Opacity(
                  opacity: opacityTween.transform(t),
                  child: Transform.translate(
                    offset: Offset(dxTween.transform(t), dyTween.transform(t)),
                    child: Transform.rotate(
                      angle: rotateTween.transform(t),
                      child: Transform.scale(
                        scale: scaleTween.transform(t),
                        child: child,
                      ),
                    ),
                  ),
                );
              },
              child: const Text(
                '💵',
                style: TextStyle(fontSize: 28),
              ),
            ),
          ),
        );
      },
    );

    overlay.insert(entry);
    controller.addStatusListener((status) {
      if (status == AnimationStatus.completed ||
          status == AnimationStatus.dismissed) {
        entry.remove();
        controller.dispose();
      }
    });
    controller.forward();
  }

  @override
  Widget build(BuildContext context) {
    final incomes = ref.watch(incomesProvider);
    final categories = ref.watch(categoriesProvider);
    final establishments = ref.watch(establishmentsProvider);
    final expenses = ref.watch(expensesProvider);
    final settings = ref.watch(settingsProvider);
    final keywords = ref.watch(keywordsProvider);

    if (incomes.isEmpty || categories.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Adicionar gasto')),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text('Cadastre ao menos uma renda e categoria.'),
          ),
        ),
      );
    }

    _incomeId ??= settings.selectedIncomeId ?? incomes.first.id;

    final filteredEst = _categoryId == null
        ? <Establishment>[]
        : establishments
            .where((item) => item.categoryId == _categoryId)
            .toList(growable: false);

    final selectedIncome = incomes.firstWhere(
      (income) => income.id == _incomeId,
      orElse: () => incomes.first,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Adicionar gasto')),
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
                                  decimal: true),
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
                            setState(() => _incomeId = incomeId);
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
            Row(
              children: [
                Expanded(
                  child: AppSelect<String>(
                    value: _categoryId,
                    items: [
                      for (final category in categories)
                        DropdownMenuItem(
                          value: category.id,
                          child: Text(category.name),
                        ),
                    ],
                    onChanged: (value) {
                      setState(() {
                        _categoryId = value;
                        _establishmentId = null;
                      });
                    },
                    label: 'Categoria',
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Selecione uma categoria';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filledTonal(
                  onPressed: () async {
                    final draft = await _showAddCategorySheet(context);
                    if (!mounted || draft == null) return;
                    final created = ref.read(categoriesProvider.notifier).add(
                          name: draft.name,
                          color: draft.color,
                        );
                    setState(() {
                      _categoryId = created.id;
                      _establishmentId = null;
                    });
                  },
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (_categoryId == null)
              const Text('Selecione uma categoria para escolher o estabelecimento.')
            else if (filteredEst.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Nenhum estabelecimento nessa categoria.',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                      FilledButton.tonal(
                        onPressed: () async {
                          final name = await _showAddEstablishmentSheet(
                            context,
                            categoryLabel: _labelForCategory(
                              categories,
                              _categoryId!,
                            ),
                          );
                          if (!mounted || name == null) return;
                          final created = ref
                              .read(establishmentsProvider.notifier)
                              .add(
                                name: name,
                                categoryId: _categoryId!,
                              );
                          setState(() {
                            _establishmentId = created.id;
                          });
                        },
                        child: const Text('Criar estabelecimento'),
                      ),
                    ],
                  ),
                ),
              )
            else
              Row(
                children: [
                  Expanded(
                    child: AppSelect<String>(
                      value: _establishmentId,
                      items: [
                        for (final establishment in filteredEst)
                          DropdownMenuItem(
                            value: establishment.id,
                            child: Text(establishment.name),
                          ),
                      ],
                      onChanged: (value) =>
                          setState(() => _establishmentId = value),
                      label: 'Estabelecimento',
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filledTonal(
                    onPressed: () async {
                      final name = await _showAddEstablishmentSheet(
                        context,
                        categoryLabel: _labelForCategory(
                          categories,
                          _categoryId!,
                        ),
                      );
                      if (!mounted || name == null) return;
                      final created =
                          ref.read(establishmentsProvider.notifier).add(
                                name: name,
                                categoryId: _categoryId!,
                              );
                      setState(() {
                        _establishmentId = created.id;
                      });
                    },
                    icon: const Icon(Icons.add),
                  ),
                ],
              ),
            const SizedBox(height: 16),
            Card(
              child: SwitchListTile(
                value: _isRecurring,
                contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                title: const Text('Gasto recorrente'),
                subtitle: const Text(
                  'Repete todo mês a partir da data selecionada.',
                ),
                onChanged: (value) {
                  setState(() {
                    _isRecurring = value;
                    if (!_isRecurring) {
                      _useIncomeDateForRecurrence = false;
                    }
                  });
                },
              ),
            ),
            if (_isRecurring) ...[
              const SizedBox(height: 8),
              Card(
                child: SwitchListTile(
                  value: _useIncomeDateForRecurrence,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                  title: Row(
                    children: [
                      const Expanded(
                        child: Text('Usar data da renda para recorrência'),
                      ),
                      IconButton(
                        icon: const Icon(Icons.help_outline, size: 20),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text('Data da Renda'),
                              content: const Text(
                                'Ao ativar, este gasto será lançado automaticamente todos os meses no mesmo dia do recebimento da sua renda.',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: const Text('Entendi'),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  onChanged: (value) =>
                      setState(() => _useIncomeDateForRecurrence = value),
                ),
              ),
            ],
            const SizedBox(height: 16),
            if (!(_isRecurring && _useIncomeDateForRecurrence)) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Data',
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                      const SizedBox(height: 8),
                      Text(Formatters.dayLabel(_date)),
                      CheckboxListTile(
                        value: _useCurrentDate,
                        controlAffinity: ListTileControlAffinity.leading,
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Usar data atual'),
                        onChanged: (value) {
                          setState(() {
                            _useCurrentDate = value ?? true;
                            if (_useCurrentDate) {
                              _date = DateTime.now();
                            }
                          });
                        },
                      ),
                      if (!_useCurrentDate)
                        OutlinedButton(
                          onPressed: () async {
                            final picked = await showDatePicker(
                              context: context,
                              firstDate: DateTime(DateTime.now().year - 1),
                              lastDate: DateTime(DateTime.now().year + 1),
                              initialDate: _date,
                            );
                            if (picked != null) {
                              setState(() => _date = picked);
                            }
                          },
                          child: const Text('Escolher data'),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Palavras chave',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    IconButton.filledTonal(
                      onPressed: () async {
                        final name = await _showAddKeywordSheet(context);
                        if (!mounted || name == null) return;
                        final created =
                            ref.read(keywordsProvider.notifier).add(name);
                        setState(() => _keywordIds.add(created.id));
                      },
                      icon: const Icon(Icons.add),
                      tooltip: 'Adicionar palavra-chave',
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (keywords.isEmpty)
                  Text(
                    'Nenhuma palavra-chave cadastrada.',
                    style: Theme.of(context).textTheme.bodySmall,
                  )
                else
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final keyword in keywords)
                        FilterChip(
                          label: Text(keyword.name),
                          selected: _keywordIds.contains(keyword.id),
                          onSelected: (selected) {
                            setState(() {
                              if (selected) {
                                _keywordIds.add(keyword.id);
                              } else {
                                _keywordIds.remove(keyword.id);
                              }
                            });
                          },
                        ),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _noteController,
              decoration: const InputDecoration(labelText: 'Observações'),
              maxLines: 2,
            ),
            const SizedBox(height: 24),
            FilledButton(
              key: _saveButtonKey,
              onPressed: () async {
                if (!(_formKey.currentState?.validate() ?? false)) return;
                if (_categoryId == null) return;

                final amount = double.parse(
                  _amountController.text.replaceAll(',', '.'),
                );

                DateTime targetDate = _useCurrentDate ? DateTime.now() : _date;
                if (_isRecurring && _useIncomeDateForRecurrence) {
                  final resetDay = selectedIncome.resetDayForMonth(DateTime.now());
                  final now = DateTime.now();
                  final lastDay = DateTime(now.year, now.month + 1, 0).day;
                  targetDate = DateTime(now.year, now.month, resetDay.clamp(1, lastDay));
                }

                final period = incomePeriodForDate(selectedIncome, targetDate);
                final periodExpenses = expandRecurringExpenses(
                  expenses
                      .where((expense) => expense.incomeId == _incomeId)
                      .toList(),
                  period.start,
                  period.end,
                  incomes,
                );
                final spent = periodExpenses.fold<double>(
                  0,
                  (sum, item) => sum + item.amount,
                );
                final available =
                    selectedIncome.amountForMonth(period.start) - spent;

                if (amount > available) {
                  AppSnackBars.show(
                    context,
                    message: 'Saldo insuficiente para este período.',
                  );
                  return;
                }

                _playMoneyAnimation();
                _date = targetDate;
                ref.read(expensesProvider.notifier).add(
                      incomeId: _incomeId!,
                      categoryId: _categoryId!,
                      establishmentId: _establishmentId,
                      keywordIds: _keywordIds.toList(growable: false),
                      amount: amount,
                      note: _noteController.text.trim().isEmpty
                          ? null
                          : _noteController.text.trim(),
                      date: _date,
                      isRecurring: _isRecurring,
                      useIncomeDateForRecurrence: _useIncomeDateForRecurrence,
                    );

                if (settings.enableHaptics) {
                  await Haptics.medium();
                }

                if (!mounted) return;
                AppSnackBars.show(
                  context,
                  message: 'Gasto criado com sucesso.',
                );
                _amountController.clear();
                _noteController.clear();
                setState(() {
                  _isRecurring = false;
                  _useIncomeDateForRecurrence = false;
                  _keywordIds.clear();
                });
              },
              child: const Text('Salvar gasto'),
            ),
          ],
        ),
      ),
    );
  }

  Future<String?> _showIncomePickerSheet(
    BuildContext context,
    List<Income> incomes,
    String selectedId,
  ) {
    final labels = [for (final income in incomes) income.name];
    final values = [for (final income in incomes) income.id];
    final selectedIndex = values.indexOf(selectedId);
    final controller = GroupButtonController(
      selectedIndex: selectedIndex >= 0 ? selectedIndex : null,
    );
    return showCenteredModal<String>(
      context: context,
      title: 'Selecionar renda',
      child: SingleChildScrollView(
        child: GroupButton(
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
      ),
    );
  }

Future<_CategoryDraft?> _showAddCategorySheet(BuildContext context) async {
  final nameController = TextEditingController();
  var selectedColor = _categoryColors.first;

  final result = await showModalBottomSheet<_CategoryDraft>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: Theme.of(context).colorScheme.surface,
    builder: (context) {
      return SizedBox(
        width: double.infinity,
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: StatefulBuilder(
            builder: (context, setState) {
              return SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Text(
                        'Nova categoria',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: TextField(
                        controller: nameController,
                        decoration:
                            const InputDecoration(labelText: 'Nome'),
                        autofocus: true,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Text(
                        'Cor',
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Wrap(
                        spacing: 12,
                        children: [
                          for (final color in _categoryColors)
                            ChoiceChip(
                              label: const SizedBox(),
                              selected: selectedColor == color,
                              onSelected: (_) =>
                                  setState(() => selectedColor = color),
                              avatar: CircleAvatar(backgroundColor: color),
                              shape: const CircleBorder(),
                              showCheckmark: false,
                              padding: const EdgeInsets.all(6),
                              side: selectedColor == color
                                  ? BorderSide(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .primary,
                                      width: 2,
                                    )
                                  : BorderSide.none,
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextButton(
                              onPressed: () =>
                                  Navigator.of(context).pop(),
                              child: const Text('Cancelar'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: FilledButton(
                              onPressed: () {
                                final name = nameController.text.trim();
                                if (name.isEmpty) return;
                                Navigator.of(context).pop(
                                  _CategoryDraft(
                                    name: name,
                                    color: selectedColor,
                                  ),
                                );
                              },
                              child: const Text('Salvar'),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              );
            },
          ),
        ),
      );
    },
  );
  return result;
}

 Future<String?> _showAddEstablishmentSheet(
  BuildContext context, {
  required String categoryLabel,
}) async {
  final nameController = TextEditingController();

  final result = await showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: Theme.of(context).colorScheme.surface,
    builder: (context) {
      return SizedBox(
        width: double.infinity,
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Text(
                    'Novo estabelecimento',
                    style:
                        Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                  ),
                ),
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: TextField(
                    controller: nameController,
                    decoration:
                        const InputDecoration(labelText: 'Nome'),
                    autofocus: true,
                  ),
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Text(
                    'Este estabelecimento será vinculado a $categoryLabel.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
                const SizedBox(height: 32),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextButton(
                          onPressed: () =>
                              Navigator.of(context).pop(),
                          child: const Text('Cancelar'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton(
                          onPressed: () {
                            final name = nameController.text.trim();
                            if (name.isEmpty) return;
                            Navigator.of(context).pop(name);
                          },
                          child: const Text('Salvar'),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      );
    },
  );
  return result;
}

Future<String?> _showAddKeywordSheet(BuildContext context) async {
  final nameController = TextEditingController();

  final result = await showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: Theme.of(context).colorScheme.surface,
    builder: (context) {
      return SizedBox(
        width: double.infinity,
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Text(
                    'Nova palavra-chave',
                    style:
                        Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                  ),
                ),
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: TextField(
                    controller: nameController,
                    decoration:
                        const InputDecoration(labelText: 'Nome'),
                    autofocus: true,
                  ),
                ),
                const SizedBox(height: 32),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextButton(
                          onPressed: () =>
                              Navigator.of(context).pop(),
                          child: const Text('Cancelar'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton(
                          onPressed: () {
                            final name = nameController.text.trim();
                            if (name.isEmpty) return;
                            Navigator.of(context).pop(name);
                          },
                          child: const Text('Salvar'),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      );
    },
  );
  return result;
}

  String _labelForCategory(List<Category> categories, String id) {
    for (final category in categories) {
      if (category.id == id) return category.name;
    }
    return 'Categoria';
  }
}

Future<Expense?> showEditExpenseModal({
  required BuildContext context,
  required Expense expense,
  required List<Income> incomes,
  required List<Category> categories,
  required List<Establishment> establishments,
  required List<Keyword> keywords,
  required String currencySymbol,
  VoidCallback? onDelete,
}) async {
  var incomeId = expense.incomeId;
  var categoryId = expense.categoryId;
  String? establishmentId = expense.establishmentId;
  var date = expense.date;
  var isRecurring = expense.isRecurring;
  var useIncomeDateForRecurrence = expense.useIncomeDateForRecurrence;
  final keywordIds = expense.keywordIds.toSet();

  final result = await showCenteredModal<Expense>(
    context: context,
    title: 'Editar gasto',
    child: StatefulBuilder(
      builder: (context, setState) {
        final amountController =
            TextEditingController(text: expense.amount.toStringAsFixed(2));
        final noteController =
            TextEditingController(text: expense.note ?? '');

        final filteredEst = establishments
            .where((item) => item.categoryId == categoryId)
            .toList(growable: false);

        if (establishmentId != null &&
            filteredEst.every((item) => item.id != establishmentId)) {
          establishmentId = null;
        }

        return SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: amountController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.deny(RegExp('-')),
                ],
                decoration: InputDecoration(
                  labelText: 'Valor',
                  prefixText: '$currencySymbol ',
                ),
              ),
              const SizedBox(height: 12),
              AppSelect<String>(
                value: incomeId,
                items: [
                  for (final income in incomes)
                    DropdownMenuItem(
                      value: income.id,
                      child: Text(income.name),
                    ),
                ],
                onChanged: (value) {
                  if (value == null) return;
                  setState(() => incomeId = value);
                },
                label: 'Renda',
              ),
              const SizedBox(height: 12),
              AppSelect<String>(
                value: categoryId,
                items: [
                  for (final category in categories)
                    DropdownMenuItem(
                      value: category.id,
                      child: Text(category.name),
                    ),
                ],
                onChanged: (value) {
                  if (value == null) return;
                  setState(() {
                    categoryId = value;
                    establishmentId = null;
                  });
                },
                label: 'Categoria',
              ),
              const SizedBox(height: 12),
              AppSelect<String>(
                value: establishmentId,
                items: [
                  for (final est in filteredEst)
                    DropdownMenuItem(
                      value: est.id,
                      child: Text(est.name),
                    ),
                ],
                onChanged: (value) => setState(() => establishmentId = value),
                label: 'Estabelecimento',
              ),
              const SizedBox(height: 12),
              SwitchListTile(
                value: isRecurring,
                title: const Text('Gasto recorrente'),
                contentPadding: EdgeInsets.zero,
                onChanged: (value) {
                  setState(() {
                    isRecurring = value;
                    if (!isRecurring) {
                      useIncomeDateForRecurrence = false;
                    }
                  });
                },
              ),
              if (isRecurring) ...[
                const SizedBox(height: 8),
                SwitchListTile(
                  value: useIncomeDateForRecurrence,
                  contentPadding: EdgeInsets.zero,
                  title: Row(
                    children: [
                      const Expanded(
                        child: Text('Usar data da renda para recorrência'),
                      ),
                      IconButton(
                        icon: const Icon(Icons.help_outline, size: 20),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text('Data da Renda'),
                              content: const Text(
                                'Ao ativar, este gasto será lançado automaticamente todos os meses no mesmo dia do recebimento da sua renda.',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: const Text('Entendi'),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  onChanged: (value) =>
                      setState(() => useIncomeDateForRecurrence = value),
                ),
              ],
              const SizedBox(height: 12),
              if (!(isRecurring && useIncomeDateForRecurrence)) ...[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Data',
                          style: Theme.of(context).textTheme.labelLarge,
                        ),
                        const SizedBox(height: 8),
                        Text(Formatters.dayLabel(date)),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: FilledButton(
                                onPressed: () {
                                  setState(() => date = DateTime.now());
                                },
                                child: const Text('Usar data atual'),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () async {
                                  final picked = await showDatePicker(
                                    context: context,
                                    firstDate:
                                        DateTime(DateTime.now().year - 1),
                                    lastDate: DateTime(DateTime.now().year + 1),
                                    initialDate: date,
                                  );
                                  if (picked != null) {
                                    setState(() => date = picked);
                                  }
                                },
                                child: const Text('Escolher data'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],
              if (keywords.isNotEmpty) ...[
                Text(
                  'Palavras chave',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final keyword in keywords)
                      FilterChip(
                        label: Text(keyword.name),
                        selected: keywordIds.contains(keyword.id),
                        onSelected: (selected) {
                          setState(() {
                            if (selected) {
                              keywordIds.add(keyword.id);
                            } else {
                              keywordIds.remove(keyword.id);
                            }
                          });
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 12),
              ],
              TextField(
                controller: noteController,
                decoration: const InputDecoration(labelText: 'Observações'),
                maxLines: 2,
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () {
                  final parsed = double.tryParse(
                    amountController.text.replaceAll(',', '.'),
                  );
                  if (parsed == null || parsed <= 0) return;

                  final updated = expense.copyWith(
                    incomeId: incomeId,
                    amount: parsed,
                    categoryId: categoryId,
                    establishmentId: establishmentId,
                    keywordIds: keywordIds.toList(growable: false),
                    note: noteController.text.trim().isEmpty
                        ? null
                        : noteController.text.trim(),
                    date: date,
                    isRecurring: isRecurring,
                    useIncomeDateForRecurrence: useIncomeDateForRecurrence,
                  );
                  Navigator.of(context).pop(updated);
                },
                child: const Text('Salvar alterações'),
              ),

              if (onDelete != null) ...[
                const SizedBox(height: 12),
                OutlinedButton(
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
                      if (context.mounted) Navigator.of(context).pop();
                      onDelete();
                    }
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Theme.of(context).colorScheme.error,
                  ),
                  child: const Text('Excluir gasto'),
                ),
              ],
            ],
          ),
        );
      },
    ),
  );
  return result;
}


class ExpenseFiltersPage extends ConsumerStatefulWidget {
  const ExpenseFiltersPage({
    super.key,
    this.initialIncomeId,
  });

  final String? initialIncomeId;

  @override
  ConsumerState<ExpenseFiltersPage> createState() =>
      _ExpenseFiltersPageState();
}

class _ExpenseFiltersPageState extends ConsumerState<ExpenseFiltersPage> {
  String? _incomeId;
  String? _categoryId;
  String? _establishmentId;
  final Set<String> _keywordIds = {};
  DateTime? _startDate;
  DateTime? _endDate;
  String _recurringFilter = 'all';

  final _minController = TextEditingController();
  final _maxController = TextEditingController();
  final _noteController = TextEditingController();

  @override
  void dispose() {
    _minController.dispose();
    _maxController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final incomes = ref.watch(incomesProvider);
    final categories = ref.watch(categoriesProvider);
    final establishments = ref.watch(establishmentsProvider);
    final keywords = ref.watch(keywordsProvider);
    final expenses = ref.watch(expensesProvider);
    final settings = ref.watch(settingsProvider);

    _incomeId ??= widget.initialIncomeId;

    final filteredEst = _categoryId == null
        ? establishments
        : establishments
            .where((item) => item.categoryId == _categoryId)
            .toList(growable: false);

    if (_establishmentId != null &&
        filteredEst.every((item) => item.id != _establishmentId)) {
      _establishmentId = null;
    }

    final minAmount = double.tryParse(
      _minController.text.replaceAll(',', '.'),
    );
    final maxAmount = double.tryParse(
      _maxController.text.replaceAll(',', '.'),
    );
    final noteQuery = _noteController.text.trim().toLowerCase();

    final filtered = expenses.where((expense) {
      if (_incomeId != null && expense.incomeId != _incomeId) return false;
      if (_categoryId != null && expense.categoryId != _categoryId) {
        return false;
      }
      if (_establishmentId != null &&
          expense.establishmentId != _establishmentId) {
        return false;
      }
      if (_recurringFilter == 'recurring' && !expense.isRecurring) {
        return false;
      }
      if (_recurringFilter == 'nonRecurring' && expense.isRecurring) {
        return false;
      }
      if (_keywordIds.isNotEmpty) {
        final match = expense.keywordIds
            .any((keywordId) => _keywordIds.contains(keywordId));
        if (!match) return false;
      }

      if (minAmount != null && expense.amount < minAmount) return false;
      if (maxAmount != null && expense.amount > maxAmount) return false;

      if (_startDate != null &&
          expense.date.isBefore(
            DateTime(_startDate!.year, _startDate!.month, _startDate!.day),
          )) {
        return false;
      }
      if (_endDate != null &&
          expense.date.isAfter(
            DateTime(
              _endDate!.year,
              _endDate!.month,
              _endDate!.day,
              23,
              59,
              59,
            ),
          )) {
        return false;
      }

      if (noteQuery.isNotEmpty) {
        final note = expense.note?.toLowerCase() ?? '';
        if (!note.contains(noteQuery)) return false;
      }

      return true;
    }).toList(growable: false)
      ..sort((a, b) => b.date.compareTo(a.date));

    final incomeById = {for (final item in incomes) item.id: item.name};
    final categoryById = {for (final item in categories) item.id: item.name};
    final establishmentById = {
      for (final item in establishments) item.id: item.name
    };

    return Scaffold(
      appBar: AppBar(
        title: const Text('Filtros de gastos'),
        actions: [
          FilledButton.icon(
            onPressed: () => Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (_) => const AddExpensePage(),
              ),
            ),
            icon: const Icon(Icons.add, size: 24),
            label: const Text('Adicionar gasto'),
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AppSelect<String?>(
            value: _incomeId,
            items: [
              const DropdownMenuItem<String?>(
                value: null,
                child: Text('Todas'),
              ),
              for (final income in incomes)
                DropdownMenuItem<String?>(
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
                child: Text('Todas'),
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
          AppSelect<String?>(
            value: _establishmentId,
            items: [
              const DropdownMenuItem<String?>(
                value: null,
                child: Text('Todos'),
              ),
              for (final est in filteredEst)
                DropdownMenuItem<String?>(
                  value: est.id,
                  child: Text(est.name),
                ),
            ],
            onChanged: (value) => setState(() => _establishmentId = value),
            label: 'Estabelecimento',
          ),
          const SizedBox(height: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Palavras chave',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              if (keywords.isEmpty)
                Text(
                  'Nenhuma palavra-chave cadastrada.',
                  style: Theme.of(context).textTheme.bodySmall,
                )
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final keyword in keywords)
                      FilterChip(
                        label: Text(keyword.name),
                        selected: _keywordIds.contains(keyword.id),
                        onSelected: (selected) {
                          setState(() {
                            if (selected) {
                              _keywordIds.add(keyword.id);
                            } else {
                              _keywordIds.remove(keyword.id);
                            }
                          });
                        },
                      ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _minController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.deny(RegExp('-')),
                  ],
                  decoration: const InputDecoration(labelText: 'Valor mínimo'),
                  onChanged: (_) => setState(() {}),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _maxController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.deny(RegExp('-')),
                  ],
                  decoration: const InputDecoration(labelText: 'Valor máximo'),
                  onChanged: (_) => setState(() {}),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      firstDate: DateTime(DateTime.now().year - 5),
                      lastDate: DateTime(DateTime.now().year + 1),
                      initialDate: _startDate ?? DateTime.now(),
                    );
                    if (picked != null) {
                      setState(() => _startDate = picked);
                    }
                  },
                  child: Text(
                    _startDate == null
                        ? 'Data inicial'
                        : Formatters.dayLabel(_startDate!),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton(
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      firstDate: DateTime(DateTime.now().year - 5),
                      lastDate: DateTime(DateTime.now().year + 1),
                      initialDate: _endDate ?? DateTime.now(),
                    );
                    if (picked != null) {
                      setState(() => _endDate = picked);
                    }
                  },
                  child: Text(
                    _endDate == null
                        ? 'Data final'
                        : Formatters.dayLabel(_endDate!),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _noteController,
            decoration: const InputDecoration(labelText: 'Observações'),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          AppSelect<String>(
            value: _recurringFilter,
            items: const [
              DropdownMenuItem(value: 'all', child: Text('Todos')),
              DropdownMenuItem(value: 'recurring', child: Text('Recorrentes')),
              DropdownMenuItem(
                value: 'nonRecurring',
                child: Text('Não recorrentes'),
              ),
            ],
            onChanged: (value) =>
                setState(() => _recurringFilter = value ?? 'all'),
            label: 'Recorrência',
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: () {
                setState(() {
                  _incomeId = null;
                  _categoryId = null;
                  _establishmentId = null;
                  _startDate = null;
                  _endDate = null;
                  _recurringFilter = 'all';
                  _minController.clear();
                  _maxController.clear();
                  _noteController.clear();
                  _keywordIds.clear();
                });
              },
              child: const Text('Limpar filtros'),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Resultados (${filtered.length})',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          if (filtered.isEmpty)
            const Text('Nenhum gasto encontrado.')
          else
            ...filtered.map((expense) {
              final category = categoryById[expense.categoryId] ?? 'Categoria';
              final establishment = expense.establishmentId == null
                  ? null
                  : establishmentById[expense.establishmentId!];
              final income = incomeById[expense.incomeId] ?? 'Renda';
              final subtitle = [
                Formatters.dayLabel(expense.date),
                category,
                if (establishment != null) establishment,
                income,
              ].join(' · ');

              return Card(
                child: ListTile(
                  title: Text(
                    Formatters.currency(
                      expense.amount,
                      symbol: settings.currencySymbol,
                    ),
                  ),
                  subtitle: Text(subtitle),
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
                            establishments: establishments,
                            keywords: keywords,
                            currencySymbol: settings.currencySymbol,
                            onDelete: () {
                                final originalId = expense.id.split('|').first;
                                ref
                                    .read(expensesProvider.notifier)
                                    .remove(originalId);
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
                                    onPressed: () =>
                                        Navigator.of(context).pop(false),
                                    child: const Text('Cancelar'),
                                  ),
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.of(context).pop(true),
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
                              ref
                                  .read(expensesProvider.notifier)
                                  .remove(originalId);
                            }
                          },
                        tooltip: 'Excluir gasto',
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}

class _CategoryDraft {
  const _CategoryDraft({
    required this.name,
    required this.color,
  });

  final String name;
  final Color color;
}