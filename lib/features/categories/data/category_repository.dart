import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/storage/hive_service.dart';
import '../domain/category.dart';

final categoriesProvider =
    NotifierProvider<CategoriesNotifier, List<Category>>(
  CategoriesNotifier.new,
);


class CategoriesNotifier extends Notifier<List<Category>> {
  final _uuid = const Uuid();

  @override
  List<Category> build() {
    final box = HiveService.box(HiveService.categoriesBox);
    final items =
        box.values.map((data) => Category.fromMap(data)).toList(growable: false);
    if (items.isNotEmpty) {
      return items..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    }

    final defaults = [
      _createDefault('Alimentação', const Color(0xFF1F8EF1)),
      _createDefault('Lazer', const Color(0xFF8A5BFF)),
      _createDefault('Saúde', const Color(0xFF34C759)),
    ];
    for (final item in defaults) {
      box.put(item.id, item.toMap());
    }
    return defaults;
  }

  Category _createDefault(String name, Color color) {
    return Category(
      id: _uuid.v4(),
      name: name,
      color: color.value,
      createdAt: DateTime.now(),
    );
  }

  Category add({
    required String name,
    required Color color,
  }) {
    final category = Category(
      id: _uuid.v4(),
      name: name,
      color: color.value,
      createdAt: DateTime.now(),
    );
    HiveService.box(HiveService.categoriesBox).put(category.id, category.toMap());
    state = [...state, category];
    return category;
  }

  void update(Category category) {
    HiveService.box(HiveService.categoriesBox).put(category.id, category.toMap());
    state = [
      for (final item in state)
        if (item.id == category.id) category else item
    ];
  }

  void remove(String id) {
    HiveService.box(HiveService.categoriesBox).delete(id);
    state = state.where((item) => item.id != id).toList(growable: false);
  }

  Category? byId(String id) {
    for (final category in state) {
      if (category.id == id) return category;
    }
    return null;
  }
}

