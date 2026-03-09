import 'package:hive_flutter/hive_flutter.dart';

class HiveService {
  static const incomesBox = 'incomes';
  static const expensesBox = 'expenses';
  static const categoriesBox = 'categories';
  static const establishmentsBox = 'establishments';
  static const limitsBox = 'limits';
  static const keywordsBox = 'keywords';
  static const settingsBox = 'settings';

  static Future<void> init() async {
    await Hive.initFlutter();
    await Future.wait([
      Hive.openBox<Map>(incomesBox),
      Hive.openBox<Map>(expensesBox),
      Hive.openBox<Map>(categoriesBox),
      Hive.openBox<Map>(establishmentsBox),
      Hive.openBox<Map>(limitsBox),
      Hive.openBox<Map>(keywordsBox),
      Hive.openBox<Map>(settingsBox),
    ]);
  }

  static Box<Map> box(String name) => Hive.box<Map>(name);

  static Future<void> clearAll() async {
    await Future.wait([
      box(incomesBox).clear(),
      box(expensesBox).clear(),
      box(categoriesBox).clear(),
      box(establishmentsBox).clear(),
      box(limitsBox).clear(),
      box(keywordsBox).clear(),
      box(settingsBox).clear(),
    ]);
  }
}
