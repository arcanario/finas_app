import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:finas_app/core/storage/hive_service.dart';
import 'package:finas_app/features/categories/data/category_repository.dart';
import 'package:finas_app/features/categories/domain/category.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../expenses/presentation/test_utils.dart';

void main() {
  setUp(() async {
    await initHiveForTest();
  });

  tearDown(() async {
    await Hive.deleteFromDisk();
  });

  test('initial state should be defaults when box is empty', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final categories = container.read(categoriesProvider);

    expect(categories.length, 3);
    expect(categories[0].name, 'Alimentação');
    expect(categories[1].name, 'Lazer');
    expect(categories[2].name, 'Saúde');

    final box = HiveService.box(HiveService.categoriesBox);
    expect(box.length, 3);
  });

  test('initial state should load from box and sort by createdAt', () async {
    final box = HiveService.box(HiveService.categoriesBox);
    final cat1 = Category(
      id: '1',
      name: 'Cat 1',
      color: 0,
      createdAt: DateTime.now().add(const Duration(minutes: 5)),
    );
    final cat2 = Category(
      id: '2',
      name: 'Cat 2',
      color: 0,
      createdAt: DateTime.now(),
    );

    await box.put(cat1.id, cat1.toMap());
    await box.put(cat2.id, cat2.toMap());

    final container = ProviderContainer();
    addTearDown(container.dispose);

    final categories = container.read(categoriesProvider);

    expect(categories.length, 2);
    expect(categories[0].id, '2');
    expect(categories[1].id, '1');
  });

  test('add() should update state and box', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final notifier = container.read(categoriesProvider.notifier);
    
    // Initial load creates 3 defaults
    final category = notifier.add(name: 'Nova', color: Colors.red);

    final state = container.read(categoriesProvider);
    expect(state.length, 4);
    expect(state.any((c) => c.id == category.id), true);

    final box = HiveService.box(HiveService.categoriesBox);
    expect(box.containsKey(category.id), true);
  });

  test('update() should update state and box', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final notifier = container.read(categoriesProvider.notifier);
    final initialCategories = container.read(categoriesProvider);
    final categoryToUpdate = initialCategories.first;

    final updatedCategory = categoryToUpdate.copyWith(name: 'Updated Name');
    notifier.update(updatedCategory);

    final state = container.read(categoriesProvider);
    expect(state.firstWhere((c) => c.id == updatedCategory.id).name, 'Updated Name');

    final box = HiveService.box(HiveService.categoriesBox);
    final mapInBox = box.get(updatedCategory.id);
    expect(Category.fromMap(mapInBox!).name, 'Updated Name');
  });

  test('remove() should update state and box', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final notifier = container.read(categoriesProvider.notifier);
    final initialCategories = container.read(categoriesProvider);
    final categoryToRemove = initialCategories.first;

    notifier.remove(categoryToRemove.id);

    final state = container.read(categoriesProvider);
    expect(state.any((c) => c.id == categoryToRemove.id), false);

    final box = HiveService.box(HiveService.categoriesBox);
    expect(box.containsKey(categoryToRemove.id), false);
  });

  test('byId() should return the correct category or null', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final notifier = container.read(categoriesProvider.notifier);
    final initialCategories = container.read(categoriesProvider);
    final first = initialCategories.first;

    expect(notifier.byId(first.id)?.name, first.name);
    expect(notifier.byId('non-existent'), null);
  });
}
