import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/hive_service.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/utils/snackbars.dart';
import '../../categories/data/category_repository.dart';
import '../../establishments/data/establishment_repository.dart';
import '../../establishments/domain/establishment.dart';
import '../../keywords/data/keyword_repository.dart';
import '../../keywords/domain/keyword.dart';
import '../../settings/data/settings_repository.dart';
import '../../../shared/widgets/app_select.dart';
import '../../../shared/widgets/centered_modal.dart';

class EstablishmentsPage extends ConsumerStatefulWidget {
  const EstablishmentsPage({super.key});

  @override
  ConsumerState<EstablishmentsPage> createState() => _EstablishmentsPageState();
}

class _EstablishmentsPageState extends ConsumerState<EstablishmentsPage> {
  final _nameController = TextEditingController();
  String? _categoryId;
  final Set<String> _keywordIds = {};
  final _categoryColors = const [
    Color(0xFF1F8EF1),
    Color(0xFF8A5BFF),
    Color(0xFF34C759),
    Color(0xFFFF9F0A),
    Color(0xFFFF375F),
  ];

  bool _establishmentIsInUse(String establishmentId) {
    final expensesBox = HiveService.box(HiveService.expensesBox);
    for (final data in expensesBox.values) {
      if (data['establishmentId'] == establishmentId) return true;
    }
    return false;
  }

  void _tryRemoveEstablishment(Establishment establishment) {
    if (_establishmentIsInUse(establishment.id)) {
      AppSnackBars.show(
        context,
        message:
            'Não é possível deletar: esse estabelecimento está em uso em '
            'gastos.',
      );
      return;
    }
    ref.read(establishmentsProvider.notifier).remove(establishment.id);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(categoriesProvider);
    final establishments = ref.watch(establishmentsProvider);
    final keywords = ref.watch(keywordsProvider);
    final settings = ref.watch(settingsProvider);

    if (categories.isNotEmpty) {
      _categoryId ??= categories.first.id;
    } else {
      _categoryId = null;
    }
    final filteredEstablishments = _categoryId == null
        ? <dynamic>[]
        : establishments
            .where(
              (item) => item.categoryId == _categoryId,
            )
            .toList(growable: false);

    return Scaffold(
      appBar: AppBar(title: const Text('Estabelecimentos')),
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
                    'Novo estabelecimento',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _nameController,
                    decoration: const InputDecoration(labelText: 'Nome'),
                  ),
                  const SizedBox(height: 12),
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
                            });
                          },
                          label: 'Categoria',
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filledTonal(
                        onPressed: () async {
                          final draft = await _showAddCategoryDialog(context);
                          if (!mounted || draft == null) return;
                          final created =
                              ref.read(categoriesProvider.notifier).add(
                                    name: draft.name,
                                    color: draft.color,
                                  );
                          setState(() {
                            _categoryId = created.id;
                          });
                        },
                        icon: const Icon(Icons.add),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Palavras chave',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                      ),
                      IconButton.filledTonal(
                        onPressed: () async {
                          final name = await _showAddKeywordDialog(context);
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
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () async {
                      final name = _nameController.text.trim();
                      if (name.isEmpty) return;
                      if (_categoryId == null) return;
                      ref.read(establishmentsProvider.notifier).add(
                            name: name,
                            categoryId: _categoryId!,
                            keywordIds: _keywordIds.toList(growable: false),
                          );
                      if (settings.enableHaptics) await Haptics.light();
                      if (!mounted) return;
                      AppSnackBars.show(
                        context,
                        message: 'Estabelecimento criado.',
                      );
                      _nameController.clear();
                      setState(() => _keywordIds.clear());
                    },
                    child: const Text('Salvar estabelecimento'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Estabelecimentos',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          if (_categoryId == null)
            const Text('Crie ou selecione uma categoria para ver resultados.')
          else if (filteredEstablishments.isEmpty)
            const Text('Nenhum estabelecimento nessa seleção.')
          else
            ...filteredEstablishments.map(
              (establishment) => Card(
                child: ListTile(
                  title: Text(establishment.name),
                  subtitle: establishment.keywordIds.isEmpty
                      ? null
                      : Text(
                          'Palavras chave: ${_labelForKeywords(
                            keywords,
                            establishment.keywordIds,
                          )}',
                        ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => _tryRemoveEstablishment(establishment),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Future<_CategoryDraft?> _showAddCategoryDialog(BuildContext context) async {
    final controller = TextEditingController();
    var selectedColor = _categoryColors.first;
    return showCenteredModal<_CategoryDraft>(
      context: context,
      title: 'Nova categoria',
      child: StatefulBuilder(
        builder: (context, setState) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: controller,
              decoration: const InputDecoration(labelText: 'Nome'),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                for (final color in _categoryColors)
                  ChoiceChip(
                    label: const Text(''),
                    selected: selectedColor == color,
                    onSelected: (_) => setState(() {
                      selectedColor = color;
                    }),
                    avatar: CircleAvatar(backgroundColor: color),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Cancelar'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () {
                      final name = controller.text.trim();
                      if (name.isEmpty) return;
                      Navigator.of(context).pop(
                        _CategoryDraft(name: name, color: selectedColor),
                      );
                    },
                    child: const Text('Salvar'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<String?> _showAddKeywordDialog(BuildContext context) async {
    final controller = TextEditingController();
    return showCenteredModal<String>(
      context: context,
      title: 'Nova palavra-chave',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: controller,
            decoration: const InputDecoration(labelText: 'Nome'),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancelar'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: () {
                    final name = controller.text.trim();
                    if (name.isEmpty) return;
                    Navigator.of(context).pop(name);
                  },
                  child: const Text('Salvar'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _labelForKeywords(List<Keyword> keywords, List<String> ids) {
    if (ids.isEmpty) return '';
    final map = {
      for (final keyword in keywords) keyword.id: keyword.name,
    };
    final labels = [
      for (final id in ids)
        if (map[id] != null) map[id]!,
    ];
    return labels.join(', ');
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
