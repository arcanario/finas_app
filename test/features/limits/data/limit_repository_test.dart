import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:finas_app/features/limits/data/limit_repository.dart';
import 'package:finas_app/features/limits/domain/limit.dart';
import 'package:finas_app/core/storage/hive_service.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../expenses/presentation/test_utils.dart';

void main() {
  group('LimitsNotifier', () {
    setUp(() async {
      await initHiveForTest();
    });

    tearDown(() async {
      await Hive.deleteFromDisk();
    });

    test('initial state should load from box', () async {
      final box = HiveService.box(HiveService.limitsBox);
      final limit = Limit(
        id: '1',
        incomeId: 'i1',
        categoryId: null,
        amount: 100.0,
        period: 'Mensal',
        color: 0,
        isRecurring: true,
        isActive: true,
        startAt: DateTime.now(),
        resetOnIncomeDate: true,
        resetDay: null,
        resetWeekday: null,
        intervalDays: null,
        createdAt: DateTime.now(),
      );
      await box.put(limit.id, limit.toMap());

      final container = ProviderContainer();
      addTearDown(container.dispose);

      final state = container.read(limitsProvider);
      expect(state, hasLength(1));
      expect(state[0].id, '1');
    });

    test('add() should update state and box', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(limitsProvider.notifier);
      notifier.add(
        incomeId: 'i1',
        amount: 200.0,
        period: 'Semanal',
        color: 0,
        isRecurring: true,
        startAt: DateTime.now(),
        resetOnIncomeDate: false,
        resetWeekday: 1,
      );

      final state = container.read(limitsProvider);
      expect(state, hasLength(1));
      expect(state[0].amount, 200.0);

      final box = HiveService.box(HiveService.limitsBox);
      expect(box.length, 1);
    });

    test('update() should update state and box', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(limitsProvider.notifier);
      notifier.add(
        incomeId: 'i1',
        amount: 200.0,
        period: 'Mensal',
        color: 0,
        isRecurring: true,
        startAt: DateTime.now(),
        resetOnIncomeDate: true,
      );
      
      final limit = container.read(limitsProvider).first;
      final updated = limit.copyWith(amount: 300.0);
      
      notifier.update(updated);

      final state = container.read(limitsProvider);
      expect(state[0].amount, 300.0);

      final box = HiveService.box(HiveService.limitsBox);
      final map = box.get(limit.id);
      expect(map!['amount'], 300.0);
    });

    test('remove() should update state and box', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(limitsProvider.notifier);
      notifier.add(
        incomeId: 'i1',
        amount: 200.0,
        period: 'Mensal',
        color: 0,
        isRecurring: true,
        startAt: DateTime.now(),
        resetOnIncomeDate: true,
      );
      
      final limit = container.read(limitsProvider).first;
      notifier.remove(limit.id);

      expect(container.read(limitsProvider), isEmpty);
      expect(HiveService.box(HiveService.limitsBox).isEmpty, true);
    });

    test('byId() and byIncome() should work', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(limitsProvider.notifier);
      notifier.add(
        incomeId: 'inc-1',
        amount: 100.0,
        period: 'Mensal',
        color: 0,
        isRecurring: true,
        startAt: DateTime.now(),
        resetOnIncomeDate: true,
      );
      
      final limit = container.read(limitsProvider).first;
      
      expect(notifier.byId(limit.id)?.id, limit.id);
      expect(notifier.byIncome('inc-1'), hasLength(1));
      expect(notifier.byIncome('other'), isEmpty);
    });
   group('Calculation Logic (via LimitsPage helpers - if we keep them there)', () {
      // Since the logic is currently inside _LimitsPageState, 
      // testing it directly via unit tests is hard without refactoring.
      // We'll test this via UI tests for now, or consider refactoring later.
    });
  });
}
