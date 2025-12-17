class CourseModel {
  final int id;
  final String courseCode;
  final String courseName;
  final int creditHours;
  final String courseType;
  final String? department;

  CourseModel({
    required this.id,
    required this.courseCode,
    required this.courseName,
    required this.creditHours,
    required this.courseType,
    this.department,
  });

  factory CourseModel.fromJson(Map<String, dynamic> json) {
    return CourseModel(
      id: json['id'],
      courseCode: json['course_code'] ?? json['code'],
      courseName: json['course_name'] ?? json['name'],
      creditHours: json['credit_hours'] ?? json['credits'] ?? 3,
      courseType: json['course_type'] ?? json['type'] ?? 'Theory',
      department: json['department'],
    );
  }
}