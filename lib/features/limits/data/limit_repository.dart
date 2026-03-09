import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/storage/hive_service.dart';
import '../domain/limit.dart';

final limitsProvider =
    NotifierProvider<LimitsNotifier, List<Limit>>(LimitsNotifier.new);

class LimitsNotifier extends Notifier<List<Limit>> {
  final _uuid = const Uuid();

  @override
  List<Limit> build() {
    final box = HiveService.box(HiveService.limitsBox);
    final items =
        box.values.map((data) => Limit.fromMap(data)).toList(growable: false);
    return items..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  void add({
    required String incomeId,
    required double amount,
    required String period,
    String? categoryId,
    required int color,
    required bool isRecurring,
    required DateTime startAt,
    bool isActive = true,
    required bool resetOnIncomeDate,
    int? resetDay,
    int? resetWeekday,
    int? intervalDays,
  }) {
    final limit = Limit(
      id: _uuid.v4(),
      incomeId: incomeId,
      categoryId: categoryId,
      amount: amount,
      period: period,
      color: color,
      isRecurring: isRecurring,
      isActive: isActive,
      startAt: startAt,
      resetOnIncomeDate: resetOnIncomeDate,
      resetDay: resetDay,
      resetWeekday: resetWeekday,
      intervalDays: intervalDays,
      createdAt: DateTime.now(),
    );
    HiveService.box(HiveService.limitsBox).put(limit.id, limit.toMap());
    state = [limit, ...state];
  }

  void remove(String id) {
    HiveService.box(HiveService.limitsBox).delete(id);
    state = state.where((item) => item.id != id).toList(growable: false);
  }

  void update(Limit limit) {
    HiveService.box(HiveService.limitsBox).put(limit.id, limit.toMap());
    state = [
      for (final item in state)
        if (item.id == limit.id) limit else item
    ]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Limit? byId(String id) {
    for (final item in state) {
      if (item.id == id) return item;
    }
    return null;
  }

  List<Limit> byIncome(String incomeId) {
    return state
        .where((item) => item.incomeId == incomeId)
        .toList(growable: false);
  }
}
