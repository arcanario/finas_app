import 'package:flutter_test/flutter_test.dart';
import 'package:finas_app/features/categories/domain/category.dart';

void main() {
  group('Category Model', () {
    final tDate = DateTime(2023, 1, 1);
    final tCategory = Category(
      id: '1',
      name: 'Test',
      color: 0xFF000000,
      createdAt: tDate,
    );

    test('should return a valid model from Map', () {
      final Map<String, dynamic> map = {
        'id': '1',
        'name': 'Test',
        'color': 0xFF000000,
        'createdAt': tDate.toIso8601String(),
      };

      final result = Category.fromMap(map);

      expect(result.id, tCategory.id);
      expect(result.name, tCategory.name);
      expect(result.color, tCategory.color);
      expect(result.createdAt, tCategory.createdAt);
    });

    test('should return a Map containing proper data', () {
      final result = tCategory.toMap();

      final expectedMap = {
        'id': '1',
        'name': 'Test',
        'color': 0xFF000000,
        'createdAt': tDate.toIso8601String(),
      };

      expect(result, expectedMap);
    });

    test('copyWith should return a new object with updated fields', () {
      final result = tCategory.copyWith(name: 'Updated');

      expect(result.name, 'Updated');
      expect(result.id, tCategory.id);
      expect(result.color, tCategory.color);
      expect(result.createdAt, tCategory.createdAt);
    });

    test('copyWith should return the same object if no fields are provided', () {
      final result = tCategory.copyWith();

      expect(result.name, tCategory.name);
      expect(result.id, tCategory.id);
      expect(result.color, tCategory.color);
      expect(result.createdAt, tCategory.createdAt);
    });
  });
}
