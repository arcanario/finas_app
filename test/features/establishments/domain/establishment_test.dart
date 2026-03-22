import 'package:flutter_test/flutter_test.dart';
import 'package:finas_app/features/establishments/domain/establishment.dart';

void main() {
  group('Establishment Model', () {
    final tDate = DateTime(2023, 1, 1);
    final tEstablishment = Establishment(
      id: '1',
      categoryId: 'cat1',
      name: 'Supermercado X',
      createdAt: tDate,
      keywordIds: const ['kw1', 'kw2'],
    );

    test('should return a valid model from Map', () {
      final Map<String, dynamic> map = {
        'id': '1',
        'categoryId': 'cat1',
        'name': 'Supermercado X',
        'createdAt': tDate.toIso8601String(),
        'keywordIds': ['kw1', 'kw2'],
      };

      final result = Establishment.fromMap(map);

      expect(result.id, tEstablishment.id);
      expect(result.categoryId, tEstablishment.categoryId);
      expect(result.name, tEstablishment.name);
      expect(result.keywordIds, tEstablishment.keywordIds);
    });

    test('should return a Map containing proper data', () {
      final result = tEstablishment.toMap();

      final expectedMap = {
        'id': '1',
        'categoryId': 'cat1',
        'name': 'Supermercado X',
        'createdAt': tDate.toIso8601String(),
        'keywordIds': ['kw1', 'kw2'],
      };

      expect(result, expectedMap);
    });

    test('copyWith should return a new object with updated fields', () {
      final result = tEstablishment.copyWith(name: 'Updated Name', categoryId: 'cat2');

      expect(result.name, 'Updated Name');
      expect(result.categoryId, 'cat2');
      expect(result.id, tEstablishment.id);
      expect(result.keywordIds, tEstablishment.keywordIds);
    });
  });
}
