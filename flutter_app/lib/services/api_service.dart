import 'dart:convert';
import 'package:http/http.dart' as http;
import 'storage_service.dart';
import '../config/api_config.dart';
import '../models/timetable_slot.dart';
import '../models/teacher_model.dart';
import '../models/room_model.dart';

class ApiService {
  static Future<Map<String, String>> _getHeaders({bool includeAuth = false}) async {
    final headers = {
      'Content-Type': 'application/json',
    };
    
    if (includeAuth) {
      final token = StorageService.getToken();
      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
      }
    }
    
    return headers;
  }

  // ========== GENERIC HTTP METHODS ==========

  static Future<Map<String, dynamic>> get(String endpoint, {bool auth = true}) async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}$endpoint'),
        headers: await _getHeaders(includeAuth: auth),
      ).timeout(const Duration(seconds: 10));

      return jsonDecode(response.body);
    } catch (e) {
      throw 'Error: ${e.toString()}';
    }
  }

  static Future<Map<String, dynamic>> post(String endpoint, Map<String, dynamic> data, {bool auth = true}) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}$endpoint'),
        headers: await _getHeaders(includeAuth: auth),
        body: jsonEncode(data),
      ).timeout(const Duration(seconds: 10));

      return jsonDecode(response.body);
    } catch (e) {
      throw 'Error: ${e.toString()}';
    }
  }

  // ========== AUTH ENDPOINTS ==========
  
  static Future<Map<String, dynamic>> login(String username, String password) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.login}'),
        headers: await _getHeaders(),
        body: jsonEncode({
          'username': username,
          'password': password,
        }),
      ).timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200 && data['success'] == true) {
        return data;
      } else {
        throw data['error'] ?? 'Login failed';
      }
    } catch (e) {
      throw 'Connection error: ${e.toString()}';
    }
  }

  // ========== TIMETABLE ENDPOINTS ==========
  
  static Future<List<TimetableSlot>> getStudentTimetable(int studentId) async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.timetableStudent}/$studentId'),
        headers: await _getHeaders(includeAuth: true),
      ).timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200 && data['success'] == true) {
        return (data['schedule'] as List)
            .map((json) => TimetableSlot.fromJson(json))
            .toList();
      } else {
        throw data['error'] ?? 'Failed to fetch timetable';
      }
    } catch (e) {
      throw 'Error: ${e.toString()}';
    }
  }

  static Future<List<TimetableSlot>> getTeacherTimetable(int teacherId) async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.timetableTeacher}/$teacherId'),
        headers: await _getHeaders(includeAuth: true),
      ).timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200 && data['success'] == true) {
        return (data['schedule'] as List)
            .map((json) => TimetableSlot.fromJson(json))
            .toList();
      } else {
        throw data['error'] ?? 'Failed to fetch timetable';
      }
    } catch (e) {
      throw 'Error: ${e.toString()}';
    }
  }

  static Future<Map<String, dynamic>> generateTimetable() async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.generateTimetable}'),
        headers: await _getHeaders(includeAuth: true),
      ).timeout(const Duration(seconds: 30));

      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        return data;
      } else {
        throw data['error'] ?? 'Failed to generate timetable';
      }
    } catch (e) {
      throw 'Error: ${e.toString()}';
    }
  }

  // ========== ADMIN ENDPOINTS ==========
  
  static Future<List<TeacherModel>> getTeachers() async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.teachers}'),
        headers: await _getHeaders(includeAuth: true),
      ).timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        return (data['teachers'] as List)
            .map((json) => TeacherModel.fromJson(json))
            .toList();
      } else {
        throw data['error'] ?? 'Failed to fetch teachers';
      }
    } catch (e) {
      throw 'Error: ${e.toString()}';
    }
  }

  static Future<List<RoomModel>> getRooms() async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.rooms}'),
        headers: await _getHeaders(includeAuth: true),
      ).timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        return (data['rooms'] as List)
            .map((json) => RoomModel.fromJson(json))
            .toList();
      } else {
        throw data['error'] ?? 'Failed to fetch rooms';
      }
    } catch (e) {
      throw 'Error: ${e.toString()}';
    }
  }

  // ========== TEACHER ENDPOINTS ==========
  
  static Future<Map<String, dynamic>> submitSwapRequest({
    required String currentSlotId,
    required String requestedSlotId,
    required String reason,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.swapRequest}'),
        headers: await _getHeaders(includeAuth: true),
        body: jsonEncode({
          'current_slot_id': currentSlotId,
          'requested_slot_id': requestedSlotId,
          'reason': reason,
        }),
      ).timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200 && data['success'] == true) {
        return data;
      } else {
        throw data['error'] ?? 'Failed to submit swap request';
      }
    } catch (e) {
      throw 'Error: ${e.toString()}';
    }
  }
}
