import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/hive_service.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/utils/snackbars.dart';
import '../../categories/data/category_repository.dart';
import '../../categories/domain/category.dart';
import '../../settings/data/settings_repository.dart';
import '../../../shared/widgets/centered_modal.dart';

class CategoriesPage extends ConsumerStatefulWidget {
  const CategoriesPage({super.key});

  @override
  ConsumerState<CategoriesPage> createState() => _CategoriesPageState();
}

class _CategoriesPageState extends ConsumerState<CategoriesPage> {
  final _nameController = TextEditingController();
  Color _selectedColor = const Color(0xFF1F8EF1);
  static const _categoryColors = [
    Color(0xFF1F8EF1),
    Color(0xFF8A5BFF),
    Color(0xFF34C759),
    Color(0xFFFF9F0A),
    Color(0xFFFF375F),
    Color(0xFF2BD9C7),
    Color(0xFF7AE582),
    Color(0xFF6FE3FF),
    Color(0xFFFFB74D),
    Color(0xFFEF5350),
    Color(0xFF64B5F6),
    Color(0xFF9575CD),
    Color(0xFF4DB6AC),
    Color(0xFFAED581),
    Color(0xFFFFD54F),
    Color(0xFFBA68C8),
    Color(0xFF4FC3F7),
    Color(0xFF81C784),
    Color(0xFFFF8A65),
    Color(0xFF90A4AE),
  ];

  Future<void> _showEditCategory(Category category) async {
    final nameController = TextEditingController(text: category.name);
    var tempColor = Color(category.color);
    final updated = await showCenteredModal<Category>(
      context: context,
      title: 'Editar categoria',
      child: StatefulBuilder(
        builder: (context, setLocalState) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Nome'),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: [
                  for (final color in _categoryColors)
                    ChoiceChip(
                      label: const Text(''),
                      selected: tempColor == color,
                      onSelected: (_) =>
                          setLocalState(() => tempColor = color),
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
                        final name = nameController.text.trim();
                        if (name.isEmpty) return;
                        Navigator.of(context).pop(
                          category.copyWith(
                            name: name,
                            color: tempColor.value,
                          ),
                        );
                      },
                      child: const Text('Salvar'),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
    if (updated != null) {
      ref.read(categoriesProvider.notifier).update(updated);
    }
  }

  bool _categoryIsInUse(String categoryId) {
    final expensesBox = HiveService.box(HiveService.expensesBox);
    for (final data in expensesBox.values) {
      if (data['categoryId'] == categoryId) return true;
    }
    final establishmentsBox = HiveService.box(HiveService.establishmentsBox);
    for (final data in establishmentsBox.values) {
      if (data['categoryId'] == categoryId) return true;
    }
    final limitsBox = HiveService.box(HiveService.limitsBox);
    for (final data in limitsBox.values) {
      if (data['categoryId'] == categoryId) return true;
    }
    return false;
  }

  void _tryRemoveCategory(Category category) {
    if (_categoryIsInUse(category.id)) {
      AppSnackBars.show(
        context,
        message:
            'Não é possível deletar: essa categoria está em uso em gastos, '
            'estabelecimentos ou limites.',
      );
      return;
    }
    ref.read(categoriesProvider.notifier).remove(category.id);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(categoriesProvider);
    final settings = ref.watch(settingsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Categorias')),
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
                    'Nova categoria',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _nameController,
                    decoration:
                        const InputDecoration(labelText: 'Nome da categoria'),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final color in _categoryColors)
                        ChoiceChip(
                          label: const Text(''),
                          selected: _selectedColor == color,
                          onSelected: (_) => setState(() {
                            _selectedColor = color;
                          }),
                          avatar: CircleAvatar(backgroundColor: color),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () async {
                      final name = _nameController.text.trim();
                      if (name.isEmpty) return;
                      ref.read(categoriesProvider.notifier).add(
                            name: name,
                            color: _selectedColor,
                          );
                      if (settings.enableHaptics) await Haptics.light();
                      if (!mounted) return;
                      AppSnackBars.show(
                        context,
                        message: 'Categoria criada.',
                      );
                      _nameController.clear();
                    },
                    child: const Text('Salvar categoria'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Categorias',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          ...categories.map(
            (category) => Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: Color(category.color),
                ),
                title: Text(category.name),
                onTap: () => _showEditCategory(category),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit_outlined),
                      onPressed: () => _showEditCategory(category),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => _tryRemoveCategory(category),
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
