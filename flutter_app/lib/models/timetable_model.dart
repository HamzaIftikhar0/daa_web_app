class TimetableSlot {
  final int id;
  final String day;
  final String timeSlot;
  final String courseCode;
  final String courseName;
  final String roomNumber;
  final String teacherName;
  final String? section;
  final String? courseType;

  TimetableSlot({
    required this.id,
    required this.day,
    required this.timeSlot,
    required this.courseCode,
    required this.courseName,
    required this.roomNumber,
    required this.teacherName,
    this.section,
    this.courseType,
  });

  factory TimetableSlot.fromJson(Map<String, dynamic> json) {
    return TimetableSlot(
      id: json['id'] ?? 0,
      day: json['day'] ?? '',
      timeSlot: json['time_slot'] ?? '',
      courseCode: json['course_code'] ?? '',
      courseName: json['course_name'] ?? '',
      roomNumber: json['room_number'] ?? json['room'] ?? '',
      teacherName: json['teacher_name'] ?? json['teacher'] ?? '',
      section: json['section'],
      courseType: json['course_type'] ?? json['type'],
    );
  }

  String get displayTime {
    if (timeSlot.contains('-')) {
      final parts = timeSlot.split('-');
      return '${parts[0].trim()}\n${parts[1].trim()}';
    }
    return timeSlot;
  }
}