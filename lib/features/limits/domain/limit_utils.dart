import 'package:flutter/material.dart';
import '../domain/limit.dart';

class LimitUtils {
  static String resetLabel(Limit limit, int incomeResetDay) {
    if (limit.period == 'Semanal') {
      return 'Semanal · ${_weekdayLabelForReset(limit.resetWeekday ?? DateTime.monday)}';
    }
    if (limit.period == 'Personalizado') {
      final interval = limit.intervalDays ?? 0;
      if (interval > 0) {
        return 'Personalizado · a cada $interval dias';
      }
      return 'Personalizado';
    }
    if (limit.resetOnIncomeDate) {
      return 'Mensal · dia $incomeResetDay';
    }
    return 'Mensal · dia ${limit.resetDay ?? incomeResetDay}';
  }

  static String _weekdayLabelForReset(int weekday) {
    return switch (weekday) {
      DateTime.monday => 'Segunda',
      DateTime.tuesday => 'Terça',
      DateTime.wednesday => 'Quarta',
      DateTime.thursday => 'Quinta',
      DateTime.friday => 'Sexta',
      DateTime.saturday => 'Sábado',
      DateTime.sunday => 'Domingo',
      _ => 'Segunda',
    };
  }

  static int daysToReset(Limit limit, int incomeResetDay, {DateTime? now}) {
    final referenceNow = now ?? DateTime.now();
    final today = DateTime(referenceNow.year, referenceNow.month, referenceNow.day);
    
    if (limit.period == 'Semanal') {
      final targetWeekday = limit.resetWeekday ?? DateTime.monday;
      var diff = targetWeekday - referenceNow.weekday;
      if (diff < 0) diff += 7;
      // Se hoje é o dia de reset, retorna 7 (próxima semana)
      return diff == 0 ? 7 : diff;
    }
    
    if (limit.period == 'Personalizado') {
      final interval = limit.intervalDays ?? 0;
      if (interval <= 0) return 0;
      final startAt = DateTime(
        limit.startAt.year,
        limit.startAt.month,
        limit.startAt.day,
      );
      if (today.isBefore(startAt)) {
        return startAt.difference(today).inDays;
      }
      var next = startAt;
      while (!next.isAfter(today)) {
        next = next.add(Duration(days: interval));
      }
      return next.difference(today).inDays;
    }
    
    // Período Mensal
    final resetDay = limit.resetOnIncomeDate
        ? incomeResetDay
        : (limit.resetDay ?? incomeResetDay);
    final lastDayOfMonth = DateTime(today.year, today.month + 1, 0).day;
    final safeDay = resetDay.clamp(1, lastDayOfMonth);
    var target = DateTime(today.year, today.month, safeDay);
    
    // Se o dia de reset já passou ou é hoje, calcula para o próximo mês
    if (target.compareTo(today) <= 0) {
      final nextMonthLast = DateTime(today.year, today.month + 2, 0).day;
      final nextSafeDay = resetDay.clamp(1, nextMonthLast);
      target = DateTime(today.year, today.month + 1, nextSafeDay);
    }
    
    return target.difference(today).inDays;
  }
}
