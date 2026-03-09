class Income {
  const Income({
    required this.id,
    required this.name,
    required this.amount,
    required this.resetDay,
    required this.amountHistory,
    required this.resetDayHistory,
    required this.resetRule,
    required this.createdAt,
  });

  final String id;
  final String name;
  final double amount;
  final int resetDay;
  final List<IncomeAmountChange> amountHistory;
  final List<IncomeResetDayChange> resetDayHistory;
  final String resetRule;
  final DateTime createdAt;

  Income copyWith({
    String? id,
    String? name,
    double? amount,
    int? resetDay,
    List<IncomeAmountChange>? amountHistory,
    List<IncomeResetDayChange>? resetDayHistory,
    String? resetRule,
    DateTime? createdAt,
  }) {
    return Income(
      id: id ?? this.id,
      name: name ?? this.name,
      amount: amount ?? this.amount,
      resetDay: resetDay ?? this.resetDay,
      amountHistory: amountHistory ?? this.amountHistory,
      resetDayHistory: resetDayHistory ?? this.resetDayHistory,
      resetRule: resetRule ?? this.resetRule,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'amount': amount,
      'resetDay': resetDay,
      'amountHistory': [
        for (final item in amountHistory) item.toMap(),
      ],
      'resetDayHistory': [
        for (final item in resetDayHistory) item.toMap(),
      ],
      'resetRule': resetRule,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Income.fromMap(Map<dynamic, dynamic> map) {
    final history = (map['amountHistory'] as List?)
            ?.map((e) => IncomeAmountChange.fromMap(e as Map))
            .toList() ??
        [];
    final resetHistory = (map['resetDayHistory'] as List?)
            ?.map((e) => IncomeResetDayChange.fromMap(e as Map))
            .toList() ??
        [];
    return Income(
      id: map['id'] as String,
      name: map['name'] as String,
      amount: (map['amount'] as num).toDouble(),
      resetDay: map['resetDay'] as int? ?? 1,
      amountHistory: history.isEmpty
          ? [
              IncomeAmountChange(
                amount: (map['amount'] as num).toDouble(),
                effectiveFrom: DateTime.parse(map['createdAt'] as String),
              ),
            ]
          : history,
      resetDayHistory: resetHistory.isEmpty
          ? [
              IncomeResetDayChange(
                resetDay: map['resetDay'] as int? ?? 1,
                effectiveFrom: DateTime.parse(map['createdAt'] as String),
              ),
            ]
          : resetHistory,
      resetRule: map['resetRule'] as String? ?? 'custom',
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }

  double amountForMonth(DateTime month) {
    final monthEnd = DateTime(month.year, month.month + 1, 0, 23, 59, 59);
    final sorted = [...amountHistory]
      ..sort((a, b) => a.effectiveFrom.compareTo(b.effectiveFrom));
    IncomeAmountChange? candidate;
    for (final item in sorted) {
      if (!item.effectiveFrom.isAfter(monthEnd)) {
        candidate = item;
      } else {
        break;
      }
    }
    if (candidate != null) return candidate.amount;
    return sorted.isNotEmpty ? sorted.first.amount : amount;
  }

  int resetDayForMonth(DateTime month) {
    if (resetRule == 'firstBusiness' || resetRule == 'fifthBusiness') {
      return _businessDayForMonth(
        month.year,
        month.month,
        resetRule == 'firstBusiness' ? 1 : 5,
      );
    }
    final monthEnd = DateTime(month.year, month.month + 1, 0, 23, 59, 59);
    final sorted = [...resetDayHistory]
      ..sort((a, b) => a.effectiveFrom.compareTo(b.effectiveFrom));
    IncomeResetDayChange? candidate;
    for (final item in sorted) {
      if (!item.effectiveFrom.isAfter(monthEnd)) {
        candidate = item;
      } else {
        break;
      }
    }
    if (candidate != null) return candidate.resetDay;
    return sorted.isNotEmpty ? sorted.first.resetDay : resetDay;
  }
}

class IncomeAmountChange {
  const IncomeAmountChange({
    required this.amount,
    required this.effectiveFrom,
  });

  final double amount;
  final DateTime effectiveFrom;

  Map<String, dynamic> toMap() {
    return {
      'amount': amount,
      'effectiveFrom': effectiveFrom.toIso8601String(),
    };
  }

  factory IncomeAmountChange.fromMap(Map<dynamic, dynamic> map) {
    return IncomeAmountChange(
      amount: (map['amount'] as num).toDouble(),
      effectiveFrom: DateTime.parse(map['effectiveFrom'] as String),
    );
  }
}

class IncomeResetDayChange {
  const IncomeResetDayChange({
    required this.resetDay,
    required this.effectiveFrom,
  });

  final int resetDay;
  final DateTime effectiveFrom;

  Map<String, dynamic> toMap() {
    return {
      'resetDay': resetDay,
      'effectiveFrom': effectiveFrom.toIso8601String(),
    };
  }

  factory IncomeResetDayChange.fromMap(Map<dynamic, dynamic> map) {
    return IncomeResetDayChange(
      resetDay: map['resetDay'] as int,
      effectiveFrom: DateTime.parse(map['effectiveFrom'] as String),
    );
  }
}

int _businessDayForMonth(int year, int month, int ordinal) {
  var day = 1;
  var count = 0;
  while (day <= 31) {
    final date = DateTime(year, month, day);
    if (date.month != month) break;
    final isBusiness =
        date.weekday != DateTime.saturday && date.weekday != DateTime.sunday;
    if (isBusiness) {
      count += 1;
      if (count == ordinal) return day;
    }
    day += 1;
  }
  return 1;
}
