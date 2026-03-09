import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/storage/hive_service.dart';
import '../domain/establishment.dart';

final establishmentsProvider =
    NotifierProvider<EstablishmentsNotifier, List<Establishment>>(
  EstablishmentsNotifier.new,
);

class EstablishmentsNotifier extends Notifier<List<Establishment>> {
  final _uuid = const Uuid();

  @override
  List<Establishment> build() {
    final box = HiveService.box(HiveService.establishmentsBox);
    final items = box.values
        .map((data) => Establishment.fromMap(data))
        .toList(growable: false);
    return items..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  }

  Establishment add({
    required String name,
    required String categoryId,
    List<String> keywordIds = const [],
  }) {
    final establishment = Establishment(
      id: _uuid.v4(),
      name: name,
      categoryId: categoryId,
      createdAt: DateTime.now(),
      keywordIds: keywordIds,
    );
    HiveService.box(HiveService.establishmentsBox)
        .put(establishment.id, establishment.toMap());
    state = [...state, establishment];
    return establishment;
  }

  void update(Establishment establishment) {
    HiveService.box(HiveService.establishmentsBox)
        .put(establishment.id, establishment.toMap());
    state = [
      for (final item in state)
        if (item.id == establishment.id) establishment else item
    ];
  }

  void remove(String id) {
    HiveService.box(HiveService.establishmentsBox).delete(id);
    state = state.where((item) => item.id != id).toList(growable: false);
  }

  List<Establishment> byCategory(String categoryId) {
    return state
        .where((item) => item.categoryId == categoryId)
        .toList(growable: false);
  }
}
