class TeacherModel {
  final int id;
  final String name;
  final String department;
  final String? phone;
  final String? email;

  TeacherModel({
    required this.id,
    required this.name,
    required this.department,
    this.phone,
    this.email,
  });

  factory TeacherModel.fromJson(Map<String, dynamic> json) {
    return TeacherModel(
      id: json['id'],
      name: json['name'],
      department: json['department'] ?? '',
      phone: json['phone'],
      email: json['email'],
    );
  }
}