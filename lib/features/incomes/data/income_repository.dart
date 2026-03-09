import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/storage/hive_service.dart';
import '../domain/income.dart';

final incomesProvider =
    NotifierProvider<IncomesNotifier, List<Income>>(IncomesNotifier.new);

class IncomesNotifier extends Notifier<List<Income>> {
  final _uuid = const Uuid();

  @override
  List<Income> build() {
    final box = HiveService.box(HiveService.incomesBox);
    final items =
        box.values.map((data) => Income.fromMap(data)).toList(growable: false);
    if (items.isNotEmpty) {
      return items..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    }

    return const [];
  }

  Income add({
    required String name,
    required double amount,
    required int resetDay,
    String resetRule = 'custom',
  }) {
    final income = Income(
      id: _uuid.v4(),
      name: name,
      amount: amount,
      resetDay: resetDay,
      amountHistory: [
        IncomeAmountChange(amount: amount, effectiveFrom: DateTime.now()),
      ],
      resetDayHistory: [
        IncomeResetDayChange(resetDay: resetDay, effectiveFrom: DateTime.now()),
      ],
      resetRule: resetRule,
      createdAt: DateTime.now(),
    );
    HiveService.box(HiveService.incomesBox).put(income.id, income.toMap());
    state = [...state, income];
    return income;
  }

  void update(Income income) {
    final current = state.firstWhere(
      (item) => item.id == income.id,
      orElse: () => income,
    );
    var updated = income.copyWith(
      amountHistory: current.amountHistory,
      resetDayHistory: current.resetDayHistory,
      resetRule: income.resetRule,
    );
    if (current.amount != income.amount) {
      final history = [
        ...current.amountHistory,
        IncomeAmountChange(amount: income.amount, effectiveFrom: DateTime.now()),
      ];
      updated = updated.copyWith(amountHistory: history);
    }
    if (current.resetDay != income.resetDay) {
      final resetHistory = [
        ...current.resetDayHistory,
        IncomeResetDayChange(
          resetDay: income.resetDay,
          effectiveFrom: DateTime.now(),
        ),
      ];
      updated = updated.copyWith(resetDayHistory: resetHistory);
    }
    HiveService.box(HiveService.incomesBox).put(updated.id, updated.toMap());
    state = [
      for (final item in state)
        if (item.id == updated.id) updated else item
    ];
  }

  void remove(String id) {
    HiveService.box(HiveService.incomesBox).delete(id);
    state = state.where((item) => item.id != id).toList(growable: false);
  }

  Income? byId(String id) {
    for (final income in state) {
      if (income.id == id) return income;
    }
    return null;
  }
}
