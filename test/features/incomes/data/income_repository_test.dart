import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:finas_app/features/incomes/data/income_repository.dart';
import 'package:finas_app/features/incomes/domain/income.dart';
import 'package:finas_app/core/storage/hive_service.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../expenses/presentation/test_utils.dart';

void main() {
  group('IncomesNotifier Integration', () {
    setUp(() async {
      await initHiveForTest();
    });

    tearDown(() async {
      await Hive.deleteFromDisk();
    });

    test('should add income and persist in state/box', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      
      final notifier = container.read(incomesProvider.notifier);
      final income = notifier.add(
        name: 'Salário',
        amount: 5000,
        resetDay: 1,
      );

      final state = container.read(incomesProvider);
      expect(state, hasLength(1));
      expect(state.first.id, income.id);
      expect(HiveService.box(HiveService.incomesBox).length, 1);
    });

    test('update() should track history', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      
      final notifier = container.read(incomesProvider.notifier);
      final income = notifier.add(name: 'S', amount: 100, resetDay: 1);
      
      // Update amount
      notifier.update(income.copyWith(amount: 200));
      
      final updated = container.read(incomesProvider).first;
      expect(updated.amount, 200);
      expect(updated.amountHistory, hasLength(2));
    });

    test('remove() should delete from state/box', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      
      final notifier = container.read(incomesProvider.notifier);
      final income = notifier.add(name: 'S', amount: 100, resetDay: 1);
      
      notifier.remove(income.id);
      
      expect(container.read(incomesProvider), isEmpty);
      expect(HiveService.box(HiveService.incomesBox).isEmpty, true);
    });
  });
}
