class Limit {
  const Limit({
    required this.id,
    required this.incomeId,
    required this.categoryId,
    required this.amount,
    required this.period,
    required this.color,
    required this.isRecurring,
    required this.isActive,
    required this.startAt,
    required this.resetOnIncomeDate,
    required this.resetDay,
    required this.resetWeekday,
    required this.intervalDays,
    required this.createdAt,
  });

  final String id;
  final String incomeId;
  final String? categoryId;
  final double amount;
  final String period;
  final int color;
  final bool isRecurring;
  final bool isActive;
  final DateTime startAt;
  final bool resetOnIncomeDate;
  final int? resetDay;
  final int? resetWeekday;
  final int? intervalDays;
  final DateTime createdAt;

  Limit copyWith({
    String? id,
    String? incomeId,
    String? categoryId,
    double? amount,
    String? period,
    int? color,
    bool? isRecurring,
    bool? isActive,
    DateTime? startAt,
    bool? resetOnIncomeDate,
    int? resetDay,
    int? resetWeekday,
    int? intervalDays,
    DateTime? createdAt,
  }) {
    return Limit(
      id: id ?? this.id,
      incomeId: incomeId ?? this.incomeId,
      categoryId: categoryId ?? this.categoryId,
      amount: amount ?? this.amount,
      period: period ?? this.period,
      color: color ?? this.color,
      isRecurring: isRecurring ?? this.isRecurring,
      isActive: isActive ?? this.isActive,
      startAt: startAt ?? this.startAt,
      resetOnIncomeDate: resetOnIncomeDate ?? this.resetOnIncomeDate,
      resetDay: resetDay ?? this.resetDay,
      resetWeekday: resetWeekday ?? this.resetWeekday,
      intervalDays: intervalDays ?? this.intervalDays,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'incomeId': incomeId,
      'categoryId': categoryId,
      'amount': amount,
      'period': period,
      'color': color,
      'isRecurring': isRecurring,
      'isActive': isActive,
      'startAt': startAt.toIso8601String(),
      'resetOnIncomeDate': resetOnIncomeDate,
      'resetDay': resetDay,
      'resetWeekday': resetWeekday,
      'intervalDays': intervalDays,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Limit.fromMap(Map<dynamic, dynamic> map) {
    return Limit(
      id: map['id'] as String,
      incomeId: map['incomeId'] as String,
      categoryId: map['categoryId'] as String?,
      amount: (map['amount'] as num).toDouble(),
      period: map['period'] as String,
      color: map['color'] as int? ?? 0xFF6AA7FF,
      isRecurring: map['isRecurring'] as bool? ?? true,
      isActive: map['isActive'] as bool? ?? true,
      startAt: map['startAt'] != null
          ? DateTime.parse(map['startAt'] as String)
          : DateTime.now(),
      resetOnIncomeDate: map['resetOnIncomeDate'] as bool? ?? true,
      resetDay: map['resetDay'] as int?,
      resetWeekday: map['resetWeekday'] as int?,
      intervalDays: map['intervalDays'] as int?,
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }
}
