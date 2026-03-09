import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';

import '../../../core/utils/formatters.dart';
import '../../categories/data/category_repository.dart';
import '../../categories/domain/category.dart';
import '../../incomes/data/income_repository.dart';
import '../../limits/data/limit_repository.dart';
import '../../limits/domain/limit.dart';
import '../../settings/data/settings_repository.dart';

class LimitsPage extends ConsumerStatefulWidget {
  const LimitsPage({super.key});

  @override
  ConsumerState<LimitsPage> createState() => _LimitsPageState();
}

class _LimitsPageState extends ConsumerState<LimitsPage> {
  static const _emptyLottieUrl =
      'https://assets9.lottiefiles.com/packages/lf20_jcikwtux.json';

  @override
  Widget build(BuildContext context) {
    final incomes = ref.watch(incomesProvider);
    final categories = ref.watch(categoriesProvider);
    final limits = ref.watch(limitsProvider);
    final settings = ref.watch(settingsProvider);

    if (incomes.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Limites')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: 160,
                  child: Lottie.network(_emptyLottieUrl, fit: BoxFit.contain),
                ),
                const SizedBox(height: 12),
                const Text('Cadastre uma renda primeiro.'),
              ],
            ),
          ),
        ),
      );
    }

    final selectedIncomeId = settings.selectedIncomeId ?? incomes.first.id;
    final selectedIncome = incomes.firstWhere(
      (income) => income.id == selectedIncomeId,
      orElse: () => incomes.first,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Limites'),
        actions: [
          FilledButton.icon(
            onPressed: () => context.push('/limits/add'),
            icon: const Icon(Icons.add, size: 24),
            label: const Text('Adicionar limite'),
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
          Text(
            'Seus limites',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          if (limits.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: 140,
                    child: Lottie.network(
                      _emptyLottieUrl,
                      fit: BoxFit.contain,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text('Nenhum limite configurado.'),
                ],
              ),
            )
          else
            ...limits.map(
              (limit) {
                Category? category;
                for (final item in categories) {
                  if (item.id == limit.categoryId) {
                    category = item;
                    break;
                  }
                }
                final isActive = limit.isActive;
                return Card(
                  child: ListTile(
                    title: Text(
                      Formatters.currency(
                        limit.amount,
                        symbol: settings.currencySymbol,
                      ),
                    ),
                    subtitle: Text(
                      limit.categoryId == null
                          ? 'Limite geral · ${_resetLabel(limit, selectedIncome.resetDay)}'
                          : '${category?.name ?? 'Categoria removida'} · ${_resetLabel(limit, selectedIncome.resetDay)}',
                    ),
                    leading: _ResetTag(
                      daysRemaining: _daysToReset(limit, selectedIncome.resetDay),
                      color: Color(limit.color),
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.edit_outlined),
                      onPressed: () =>
                          context.push('/limits/edit/${limit.id}'),
                    ),
                    tileColor:
                        isActive ? null : Theme.of(context).colorScheme.surfaceContainerLow,
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  String _resetLabel(Limit limit, int incomeResetDay) {
    if (limit.period == 'Semanal') {
      return 'Semanal · ${_weekdayLabelForReset(limit.resetWeekday ?? DateTime.monday)}';
    }
    if (limit.period == 'Personalizado') {
      final interval = limit.intervalDays ?? 0;
      if (interval > 0) {
        return 'Personalizado · a cada $interval dias';
      }
      return 'Personalizado';
    }
    if (limit.resetOnIncomeDate) {
      return 'Mensal · dia $incomeResetDay';
    }
    return 'Mensal · dia ${limit.resetDay ?? incomeResetDay}';
  }

  String _weekdayLabelForReset(int weekday) {
    return switch (weekday) {
      DateTime.monday => 'Segunda',
      DateTime.tuesday => 'Terça',
      DateTime.wednesday => 'Quarta',
      DateTime.thursday => 'Quinta',
      DateTime.friday => 'Sexta',
      DateTime.saturday => 'Sábado',
      DateTime.sunday => 'Domingo',
      _ => 'Segunda',
    };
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
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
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

