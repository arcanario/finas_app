import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../settings/data/settings_repository.dart';

class HomeChartsEditPage extends ConsumerStatefulWidget {
  const HomeChartsEditPage({super.key});

  @override
  ConsumerState<HomeChartsEditPage> createState() => _HomeChartsEditPageState();
}

class _HomeChartsEditPageState extends ConsumerState<HomeChartsEditPage> {
  late List<String> _order;
  late Set<String> _visible;

  @override
  void initState() {
    super.initState();
    final settings = ref.read(settingsProvider);
    _order = List.of(settings.homeChartsOrder);
    _visible = settings.homeChartsVisible.toSet();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Editar gráficos')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _ChartsEditCard(
            title: 'Gráficos disponíveis',
            subtitle: 'Reordene e escolha o que aparece na Home.',
            child: ReorderableListView(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              onReorder: (oldIndex, newIndex) {
                setState(() {
                  final item = _order.removeAt(oldIndex);
                  _order.insert(
                    newIndex > oldIndex ? newIndex - 1 : newIndex,
                    item,
                  );
                });
              },
              children: [
                for (final id in _order)
                  CheckboxListTile(
                    key: ValueKey(id),
                    value: _visible.contains(id),
                    controlAffinity: ListTileControlAffinity.leading,
                    title: Text(_chartLabel(id)),
                    subtitle: Text(_chartSubtitle(id)),
                    onChanged: (value) {
                      setState(() {
                        if (value ?? false) {
                          _visible.add(id);
                        } else {
                          _visible.remove(id);
                        }
                      });
                    },
                    secondary: const Icon(Icons.drag_handle),
                  ),
              ],
            ),
          ).animate().fadeIn(duration: 350.ms).slideY(begin: 0.05),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: () {
              ref.read(settingsProvider.notifier).updateHomeChartsOrder(_order);
              ref
                  .read(settingsProvider.notifier)
                  .updateHomeChartsVisible(_visible.toList());
              Navigator.of(context).pop();
            },
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
            ),
            child: const Text('Salvar alterações'),
          ).animate().fadeIn(duration: 350.ms, delay: 120.ms),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () => Navigator.of(context).pop(),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
            ),
            child: const Text('Voltar'),
          ).animate().fadeIn(duration: 350.ms, delay: 180.ms),
        ],
      ),
    );
  }

  String _chartLabel(String id) {
    return switch (id) {
      'categoryShare' => 'Gastos por categoria',
      'dailyExpenses' => 'Gastos por dia',
      'cumulative' => 'Acumulado no mês',
      'weekday' => 'Gastos por dia da semana',
      'topCategories' => 'Top categorias',
      'topEstablishments' => 'Top estabelecimentos',
      _ => id,
    };
  }

  String _chartSubtitle(String id) {
    return switch (id) {
      'categoryShare' => 'Distribuição geral por categoria.',
      'dailyExpenses' => 'Volume diário no mês selecionado.',
      'cumulative' => 'Crescimento do gasto ao longo do mês.',
      'weekday' => 'Padrão de gastos na semana.',
      'topCategories' => 'Categorias que mais consomem.',
      'topEstablishments' => 'Locais com maior gasto.',
      _ => '',
    };
  }
}

class _ChartsEditCard extends StatelessWidget {
  const _ChartsEditCard({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: Theme.of(context)
                  .textTheme
                  .labelMedium
                  ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}
