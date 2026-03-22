import 'package:flutter_test/flutter_test.dart';
import 'package:finas_app/features/keywords/domain/keyword.dart';

void main() {
  group('Keyword Model', () {
    final tDate = DateTime(2023, 1, 1);
    final tKeyword = Keyword(
      id: '1',
      name: 'Test',
      createdAt: tDate,
    );

    test('should return a valid model from Map', () {
      final Map<String, dynamic> map = {
        'id': '1',
        'name': 'Test',
        'createdAt': tDate.toIso8601String(),
      };

      final result = Keyword.fromMap(map);

      expect(result.id, tKeyword.id);
      expect(result.name, tKeyword.name);
      expect(result.createdAt, tKeyword.createdAt);
    });

    test('should return a Map containing proper data', () {
      final result = tKeyword.toMap();

      final expectedMap = {
        'id': '1',
        'name': 'Test',
        'createdAt': tDate.toIso8601String(),
      };

      expect(result, expectedMap);
    });

    test('copyWith should return a new object with updated fields', () {
      final result = tKeyword.copyWith(name: 'Updated');

      expect(result.name, 'Updated');
      expect(result.id, tKeyword.id);
      expect(result.createdAt, tKeyword.createdAt);
    });
  });
}
