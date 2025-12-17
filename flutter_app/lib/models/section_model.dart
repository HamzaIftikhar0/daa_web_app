class SectionModel {
  final int id;
  final String name;
  final int? departmentId;
  final String? departmentName;
  final int semester;
  final int strength;
  final String? academicYear;
  final bool isActive;
  final int? studentCount;

  SectionModel({
    required this.id,
    required this.name,
    this.departmentId,
    this.departmentName,
    required this.semester,
    required this.strength,
    this.academicYear,
    this.isActive = true,
    this.studentCount,
  });

  factory SectionModel.fromJson(Map<String, dynamic> json) {
    return SectionModel(
      id: json['id'],
      name: json['name'],
      departmentId: json['department_id'],
      departmentName: json['department_name'],
      semester: json['semester'],
      strength: json['strength'],
      academicYear: json['academic_year'],
      isActive: json['is_active'] ?? true,
      studentCount: json['student_count'],
    );
  }
}
