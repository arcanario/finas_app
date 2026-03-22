import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:finas_app/features/keywords/data/keyword_repository.dart';
import 'package:finas_app/features/keywords/domain/keyword.dart';
import 'package:finas_app/core/storage/hive_service.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../expenses/presentation/test_utils.dart';

void main() {
  group('KeywordsNotifier Integration', () {
    setUp(() async {
      await initHiveForTest();
    });

    tearDown(() async {
      await Hive.deleteFromDisk();
    });

    test('initial state should have defaults when box is empty', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final state = container.read(keywordsProvider);
      expect(state, hasLength(3));
      expect(state[0].name, 'Mercado');
      expect(state[1].name, 'Farmácia');
      expect(state[2].name, 'Lanches');
    });

    test('initial state should load from box and sort by createdAt', () async {
      final box = HiveService.box(HiveService.keywordsBox);
      final kw1 = Keyword(id: '1', name: 'Z', createdAt: DateTime.now().add(const Duration(minutes: 5)));
      final kw2 = Keyword(id: '2', name: 'A', createdAt: DateTime.now());
      
      await box.put(kw1.id, kw1.toMap());
      await box.put(kw2.id, kw2.toMap());

      final container = ProviderContainer();
      addTearDown(container.dispose);

      final state = container.read(keywordsProvider);
      expect(state, hasLength(2));
      expect(state[0].id, '2');
      expect(state[1].id, '1');
    });

    test('add() should update state and box', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(keywordsProvider.notifier);
      final keyword = notifier.add('Combustível');

      final state = container.read(keywordsProvider);
      expect(state.any((k) => k.id == keyword.id), true);
      expect(HiveService.box(HiveService.keywordsBox).containsKey(keyword.id), true);
    });

    test('update() should update state and box', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(keywordsProvider.notifier);
      final initial = container.read(keywordsProvider).first;
      final updated = initial.copyWith(name: 'Updated Name');
      
      notifier.update(updated);

      final state = container.read(keywordsProvider);
      expect(state.firstWhere((k) => k.id == initial.id).name, 'Updated Name');
      expect(HiveService.box(HiveService.keywordsBox).get(initial.id)!['name'], 'Updated Name');
    });

    test('remove() should update state and box', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(keywordsProvider.notifier);
      final initial = container.read(keywordsProvider).first;
      
      notifier.remove(initial.id);

      final state = container.read(keywordsProvider);
      expect(state.any((k) => k.id == initial.id), false);
      expect(HiveService.box(HiveService.keywordsBox).containsKey(initial.id), false);
    });
  });
}
