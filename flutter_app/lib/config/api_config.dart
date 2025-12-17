class ApiConfig {
  // Change this based on your environment
  static const String baseUrl = 'http://10.0.2.2:5000'; // Android Emulator
  // static const String baseUrl = 'http://localhost:5000'; // iOS Simulator
  // static const String baseUrl = 'http://192.168.1.100:5000'; // Physical Device
  
  // Auth Endpoints
  static const String login = '/api/auth/login';
  static const String register = '/api/auth/register';
  static const String me = '/api/auth/me';
  static const String changePassword = '/api/auth/change-password';
  static const String logout = '/api/auth/logout';
  
  // Timetable Endpoints
  static const String timetableStudent = '/timetable/student';
  static const String timetableTeacher = '/timetable/teacher';
  static const String timetableAdmin = '/timetable/admin';
  static const String generateTimetable = '/timetable/generate';
  
  // Admin Endpoints
  static const String teachers = '/admin/teachers';
  static const String rooms = '/admin/rooms';
  static const String courses = '/admin/courses';
  static const String students = '/admin/students';
  
  // Teacher Endpoints
  static const String swapRequest = '/teacher/swap-request';
  static const String teacherSchedule = '/teacher/schedule';
  
  // Student Endpoints
  static const String studentProfile = '/student/profile';
}
