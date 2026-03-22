import 'package:equatable/equatable.dart';

class Expense extends Equatable {
  const Expense({
    required this.id,
    required this.incomeId,
    required this.categoryId,
    required this.amount,
    required this.date,
    this.establishmentId,
    this.keywordIds = const [],
    this.note,
    this.isRecurring = false,
    this.useIncomeDateForRecurrence = false,
  });

  final String id;
  final String incomeId;
  final String categoryId;
  final String? establishmentId;
  final List<String> keywordIds;
  final double amount;
  final DateTime date;
  final String? note;
  final bool isRecurring;
  final bool useIncomeDateForRecurrence;

  @override
  List<Object?> get props => [
        id,
        incomeId,
        categoryId,
        establishmentId,
        keywordIds,
        amount,
        date,
        note,
        isRecurring,
        useIncomeDateForRecurrence,
      ];

  Expense copyWith({
    String? id,
    String? incomeId,
    String? categoryId,
    String? establishmentId,
    List<String>? keywordIds,
    double? amount,
    DateTime? date,
    String? note,
    bool? isRecurring,
    bool? useIncomeDateForRecurrence,
  }) {
    return Expense(
      id: id ?? this.id,
      incomeId: incomeId ?? this.incomeId,
      categoryId: categoryId ?? this.categoryId,
      establishmentId: establishmentId ?? this.establishmentId,
      keywordIds: keywordIds ?? this.keywordIds,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      note: note ?? this.note,
      isRecurring: isRecurring ?? this.isRecurring,
      useIncomeDateForRecurrence:
          useIncomeDateForRecurrence ?? this.useIncomeDateForRecurrence,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'incomeId': incomeId,
      'categoryId': categoryId,
      'establishmentId': establishmentId,
      'keywordIds': keywordIds,
      'amount': amount,
      'date': date.toIso8601String(),
      'note': note,
      'isRecurring': isRecurring,
      'useIncomeDateForRecurrence': useIncomeDateForRecurrence,
    };
  }

  factory Expense.fromMap(Map<dynamic, dynamic> map) {
    return Expense(
      id: map['id'] as String,
      incomeId: map['incomeId'] as String,
      categoryId: map['categoryId'] as String,
      establishmentId: map['establishmentId'] as String?,
      keywordIds: map['keywordIds'] != null
          ? List<String>.from(map['keywordIds'] as List)
          : const [],
      amount: (map['amount'] as num).toDouble(),
      date: DateTime.parse(map['date'] as String),
      note: map['note'] as String?,
      isRecurring: map['isRecurring'] as bool? ?? false,
      useIncomeDateForRecurrence:
          map['useIncomeDateForRecurrence'] as bool? ?? false,
    );
  }
}
