class Establishment {
  const Establishment({
    required this.id,
    required this.categoryId,
    required this.name,
    required this.createdAt,
    this.keywordIds = const [],
  });

  final String id;
  final String categoryId;
  final String name;
  final DateTime createdAt;
  final List<String> keywordIds;

  Establishment copyWith({
    String? id,
    String? categoryId,
    String? name,
    DateTime? createdAt,
    List<String>? keywordIds,
  }) {
    return Establishment(
      id: id ?? this.id,
      categoryId: categoryId ?? this.categoryId,
      name: name ?? this.name,
      createdAt: createdAt ?? this.createdAt,
      keywordIds: keywordIds ?? this.keywordIds,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'categoryId': categoryId,
      'name': name,
      'createdAt': createdAt.toIso8601String(),
      'keywordIds': keywordIds,
    };
  }

  factory Establishment.fromMap(Map<dynamic, dynamic> map) {
    return Establishment(
      id: map['id'] as String,
      categoryId: map['categoryId'] as String,
      name: map['name'] as String,
      createdAt: DateTime.parse(map['createdAt'] as String),
      keywordIds: map['keywordIds'] != null
          ? List<String>.from(map['keywordIds'] as List)
          : const [],
    );
  }
}
