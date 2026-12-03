class Journal {
  final String id;
  final String name;
  final DateTime createdAt;

  Journal({
    required this.id,
    required this.name,
    required this.createdAt,
  });

  Journal copyWith({
    String? id,
    String? name,
    DateTime? createdAt,
  }) {
    return Journal(
      id: id ?? this.id,
      name: name ?? this.name,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
