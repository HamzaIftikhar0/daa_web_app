class TimetableSlot {
  final String id;
  final String day;
  final String timeSlot;
  final String? courseCode;
  final String? courseName;
  final String? instructorName;
  final String? roomNumber;
  final bool isAvailable;

  TimetableSlot({
    required this.id,
    required this.day,
    required this.timeSlot,
    this.courseCode,
    this.courseName,
    this.instructorName,
    this.roomNumber,
    this.isAvailable = true,
  });

  factory TimetableSlot.fromJson(Map<String, dynamic> json) {
    return TimetableSlot(
      id: json['id'] as String? ?? '',
      day: json['day'] as String? ?? '',
      timeSlot: json['timeSlot'] as String? ?? '',
      courseCode: json['courseCode'] as String?,
      courseName: json['courseName'] as String?,
      instructorName: json['instructorName'] as String?,
      roomNumber: json['roomNumber'] as String?,
      isAvailable: json['isAvailable'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'day': day,
      'timeSlot': timeSlot,
      'courseCode': courseCode,
      'courseName': courseName,
      'instructorName': instructorName,
      'roomNumber': roomNumber,
      'isAvailable': isAvailable,
    };
  }
}
