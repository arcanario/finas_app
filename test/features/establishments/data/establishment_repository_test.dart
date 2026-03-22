import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:finas_app/features/establishments/data/establishment_repository.dart';
import 'package:finas_app/features/establishments/domain/establishment.dart';
import 'package:finas_app/core/storage/hive_service.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../expenses/presentation/test_utils.dart';

void main() {
  group('EstablishmentsNotifier Integration', () {
    setUp(() async {
      await initHiveForTest();
    });

    tearDown(() async {
      await Hive.deleteFromDisk();
    });

    test('initial state should load from box and sort by createdAt', () async {
      final box = HiveService.box(HiveService.establishmentsBox);
      final est1 = Establishment(id: '1', categoryId: 'c1', name: 'Z', createdAt: DateTime.now().add(const Duration(minutes: 5)));
      final est2 = Establishment(id: '2', categoryId: 'c1', name: 'A', createdAt: DateTime.now());
      
      await box.put(est1.id, est1.toMap());
      await box.put(est2.id, est2.toMap());

      final container = ProviderContainer();
      addTearDown(container.dispose);

      final state = container.read(establishmentsProvider);
      expect(state, hasLength(2));
      expect(state[0].id, '2');
      expect(state[1].id, '1');
    });

    test('add() should update state and box', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(establishmentsProvider.notifier);
      final est = notifier.add(name: 'Mercado', categoryId: 'cat1', keywordIds: ['k1']);

      final state = container.read(establishmentsProvider);
      expect(state.any((e) => e.id == est.id), true);
      expect(HiveService.box(HiveService.establishmentsBox).containsKey(est.id), true);
    });

    test('update() should update state and box', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(establishmentsProvider.notifier);
      final initial = notifier.add(name: 'Old', categoryId: 'c1');
      final updated = initial.copyWith(name: 'New');
      
      notifier.update(updated);

      final state = container.read(establishmentsProvider);
      expect(state.firstWhere((e) => e.id == initial.id).name, 'New');
      expect(HiveService.box(HiveService.establishmentsBox).get(initial.id)!['name'], 'New');
    });

    test('remove() should update state and box', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(establishmentsProvider.notifier);
      final est = notifier.add(name: 'Test', categoryId: 'c1');
      
      notifier.remove(est.id);

      final state = container.read(establishmentsProvider);
      expect(state.any((e) => e.id == est.id), false);
      expect(HiveService.box(HiveService.establishmentsBox).containsKey(est.id), false);
    });

    test('byCategory() should filter correctly', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(establishmentsProvider.notifier);
      notifier.add(name: 'Est 1', categoryId: 'cat-a');
      notifier.add(name: 'Est 2', categoryId: 'cat-b');
      
      final resultA = notifier.byCategory('cat-a');
      expect(resultA, hasLength(1));
      expect(resultA[0].name, 'Est 1');
    });
  });
}
