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
import '../../limits/domain/limit_utils.dart';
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
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => context.push('/limits/add'),
                    icon: const Icon(Icons.add, size: 32),
                    label: const Text('Adicionar limite'),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      textStyle: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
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
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: SizedBox(
              width: double.infinity,
              child: FilledButton.tonalIcon(
                onPressed: () => context.push('/limits/add'),
                icon: const Icon(Icons.add, size: 40),
                label: const Text('Adicionar limite'),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  textStyle: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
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
                          ? 'Limite geral · ${LimitUtils.resetLabel(limit, selectedIncome.resetDay)}'
                          : '${category?.name ?? 'Categoria removida'} · ${LimitUtils.resetLabel(limit, selectedIncome.resetDay)}',
                    ),
                    leading: _ResetTag(
                      daysRemaining: LimitUtils.daysToReset(limit, selectedIncome.resetDay),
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
