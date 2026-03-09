import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:reorderables/reorderables.dart';

import '../../settings/data/settings_repository.dart';

class HomeEditPage extends ConsumerStatefulWidget {
  const HomeEditPage({super.key});

  @override
  ConsumerState<HomeEditPage> createState() => _HomeEditPageState();
}

class _HomeEditPageState extends ConsumerState<HomeEditPage> {
  late List<String> _blockOrder;
  late List<String> _infoOrder;
  late List<String> _quickOrder;
  String? _pinnedQuick;

  @override
  void initState() {
    super.initState();
    final settings = ref.read(settingsProvider);
    _blockOrder = List.of(settings.homeBlockOrder);
    _infoOrder = List.of(settings.homeInfoOrder);
    _quickOrder = List.of(settings.homeQuickOrder);
    _pinnedQuick = settings.homePinnedQuick;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Editar Home'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _EditSectionCard(
            title: 'Ordem dos blocos',
            subtitle: 'Arraste para mudar a ordem dos 4 blocos principais.',
            child: ReorderableListView(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              onReorder: (oldIndex, newIndex) {
                setState(() {
                  final item = _blockOrder.removeAt(oldIndex);
                  _blockOrder.insert(
                    newIndex > oldIndex ? newIndex - 1 : newIndex,
                    item,
                  );
                });
              },
              children: [
                for (final blockId in _blockOrder)
                  ListTile(
                    key: ValueKey(blockId),
                    title: Text(_blockLabel(blockId)),
                    trailing: const Icon(Icons.drag_handle),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _EditSectionCard(
            title: 'Ordem dos informativos',
            subtitle: 'Arraste para mudar os cards internos.',
            child: ReorderableWrap(
              spacing: 8,
              runSpacing: 8,
              onReorder: (oldIndex, newIndex) {
                setState(() {
                  final item = _infoOrder.removeAt(oldIndex);
                  _infoOrder.insert(newIndex, item);
                });
              },
              children: [
                for (final infoId in _infoOrder)
                  _EditChip(
                    key: ValueKey(infoId),
                    label: _infoLabel(infoId),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _EditSectionCard(
            title: 'Ordem do acesso rápido',
            subtitle: 'Arraste para mudar e toque no pin para definir o padrão.',
            child: ReorderableWrap(
              spacing: 8,
              runSpacing: 8,
              onReorder: (oldIndex, newIndex) {
                setState(() {
                  final item = _quickOrder.removeAt(oldIndex);
                  _quickOrder.insert(newIndex, item);
                });
              },
              children: [
                for (final quickId in _quickOrder)
                  _EditChip(
                    key: ValueKey(quickId),
                    label: _quickLabel(quickId),
                    pinned: _pinnedQuick == quickId,
                    onPin: () {
                      setState(() {
                        _pinnedQuick = _pinnedQuick == quickId ? null : quickId;
                      });
                    },
                  ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: () {
              ref.read(settingsProvider.notifier).updateHomeBlockOrder(_blockOrder);
              ref.read(settingsProvider.notifier).updateHomeInfoOrder(_infoOrder);
              ref.read(settingsProvider.notifier).updateHomeQuickOrder(_quickOrder);
              ref
                  .read(settingsProvider.notifier)
                  .updateHomePinnedQuick(_pinnedQuick);
              Navigator.of(context).pop();
            },
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
            ),
            child: const Text('Salvar alterações'),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () => Navigator.of(context).pop(),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
            ),
            child: const Text('Voltar'),
          ),
        ],
      ),
    );
  }

  String _blockLabel(String id) {
    return switch (id) {
      'income' => 'Renda',
      'info' => 'Informativos',
      'quick' => 'Acesso rápido',
      'sections' => 'Dados',
      _ => id,
    };
  }

  String _infoLabel(String id) {
    return switch (id) {
      'income' => 'Renda',
      'expenses' => 'Gastos totais',
      'balance' => 'Saldo',
      'day' => 'Dia',
      _ => id,
    };
  }

  String _quickLabel(String id) {
    return switch (id) {
      'dashboard' => 'Dados',
      'expenses' => 'Últimos gastos',
      'limits' => 'Limites',
      _ => id,
    };
  }
}

class _EditChip extends StatelessWidget {
  const _EditChip({
    super.key,
    required this.label,
    this.pinned = false,
    this.onPin,
  });

  final String label;
  final bool pinned;
  final VoidCallback? onPin;

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text(label),
      avatar: const Icon(Icons.drag_indicator, size: 16),
      deleteIcon: Icon(
        pinned ? Icons.push_pin : Icons.push_pin_outlined,
        size: 18,
      ),
      onDeleted: onPin,
    );
  }
}

class _EditSectionCard extends StatelessWidget {
  const _EditSectionCard({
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
