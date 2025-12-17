class UserModel {
  final int id;
  final String username;
  final String role;
  final String fullName;
  final String? section;
  final String? department;

  UserModel({
    required this.id,
    required this.username,
    required this.role,
    required this.fullName,
    this.section,
    this.department,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      username: json['username'],
      role: json['role'],
      fullName: json['full_name'] ?? json['name'] ?? '',
      section: json['section'],
      department: json['department'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'role': role,
      'full_name': fullName,
      'section': section,
      'department': department,
    };
  }

  bool get isAdmin => role.toLowerCase() == 'admin';
  bool get isTeacher => role.toLowerCase() == 'teacher';
  bool get isStudent => role.toLowerCase() == 'student';
}
