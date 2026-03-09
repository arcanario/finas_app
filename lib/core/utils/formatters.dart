import 'package:intl/intl.dart';

class Formatters {
  Formatters._();

  static String currency(double value, {String symbol = 'R\$'}) {
    final format = NumberFormat.currency(
      locale: 'pt_BR',
      symbol: symbol,
      decimalDigits: 2,
    );
    return format.format(value);
  }

  static String monthLabel(DateTime date) {
    final format = DateFormat('MMM yyyy', 'pt_BR');
    return format.format(date);
  }

  static String monthYearLabel(DateTime date) {
    final format = DateFormat('MMMM yyyy', 'pt_BR');
    return format.format(date);
  }

  static String dayLabel(DateTime date) {
    final format = DateFormat('dd/MM/yyyy', 'pt_BR');
    return format.format(date);
  }

  static String shortDayLabel(DateTime date) {
    final format = DateFormat('dd/MM', 'pt_BR');
    return format.format(date);
  }
}
