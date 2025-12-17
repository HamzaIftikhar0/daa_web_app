class TimetableEntry {
  final String id;
  final String day;
  final String timeSlot;
  final String courseCode;
  final String courseName;
  final String instructorName;
  final String roomNumber;
  final String? roomName;

  TimetableEntry({
    required this.id,
    required this.day,
    required this.timeSlot,
    required this.courseCode,
    required this.courseName,
    required this.instructorName,
    required this.roomNumber,
    this.roomName,
  });

  factory TimetableEntry.fromJson(Map<String, dynamic> json) {
    return TimetableEntry(
      id: json['id'] as String? ?? '',
      day: json['day'] as String? ?? '',
      timeSlot: json['timeSlot'] as String? ?? '',
      courseCode: json['courseCode'] as String? ?? '',
      courseName: json['courseName'] as String? ?? '',
      instructorName: json['instructorName'] as String? ?? '',
      roomNumber: json['roomNumber'] as String? ?? '',
      roomName: json['roomName'] as String?,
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
      'roomName': roomName,
    };
  }
}
