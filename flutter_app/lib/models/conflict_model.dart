class ConflictModel {
  final int id;
  final String conflictType;
  final String description;
  final String severity;
  final bool isResolved;
  final String createdAt;

  ConflictModel({
    required this.id,
    required this.conflictType,
    required this.description,
    required this.severity,
    this.isResolved = false,
    required this.createdAt,
  });

  factory ConflictModel.fromJson(Map<String, dynamic> json) {
    return ConflictModel(
      id: json['id'],
      conflictType: json['conflict_type'],
      description: json['description'],
      severity: json['severity'],
      isResolved: json['is_resolved'] ?? false,
      createdAt: json['created_at'],
    );
  }
}
