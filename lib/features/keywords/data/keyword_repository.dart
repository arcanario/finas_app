import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/storage/hive_service.dart';
import '../domain/keyword.dart';

final keywordsProvider =
    NotifierProvider<KeywordsNotifier, List<Keyword>>(KeywordsNotifier.new);

class KeywordsNotifier extends Notifier<List<Keyword>> {
  final _uuid = const Uuid();

  @override
  List<Keyword> build() {
    final box = HiveService.box(HiveService.keywordsBox);
    final items =
        box.values.map((data) => Keyword.fromMap(data)).toList(growable: false);
    if (items.isNotEmpty) {
      return items..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    }

    final defaults = [
      _createDefault('Mercado'),
      _createDefault('Farmácia'),
      _createDefault('Lanches'),
    ];
    for (final item in defaults) {
      box.put(item.id, item.toMap());
    }
    return defaults;
  }

  Keyword _createDefault(String name) {
    return Keyword(
      id: _uuid.v4(),
      name: name,
      createdAt: DateTime.now(),
    );
  }

  Keyword add(String name) {
    final keyword = Keyword(
      id: _uuid.v4(),
      name: name,
      createdAt: DateTime.now(),
    );
    HiveService.box(HiveService.keywordsBox).put(keyword.id, keyword.toMap());
    state = [...state, keyword];
    return keyword;
  }

  void update(Keyword keyword) {
    HiveService.box(HiveService.keywordsBox).put(keyword.id, keyword.toMap());
    state = [
      for (final item in state)
        if (item.id == keyword.id) keyword else item
    ];
  }

  void remove(String id) {
    HiveService.box(HiveService.keywordsBox).delete(id);
    state = state.where((item) => item.id != id).toList(growable: false);
  }
}
