import 'package:flutter/foundation.dart';
import '../models/timetable_slot.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';

class TimetableProvider with ChangeNotifier {
  List<TimetableSlot> _slots = [];
  bool _isLoading = false;
  String? _error;

  List<TimetableSlot> get slots => _slots;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchTimetable(UserModel user) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      if (user.isStudent) {
        _slots = await ApiService.getStudentTimetable(user.id);
      } else if (user.isTeacher) {
        _slots = await ApiService.getTeacherTimetable(user.id);
      }
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Map<String, List<TimetableSlot>> getSlotsByDay() {
    final days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday'];
    final result = <String, List<TimetableSlot>>{};
    
    for (final day in days) {
      result[day] = _slots.where((slot) => slot.day == day).toList();
    }
    
    return result;
  }

  void clear() {
    _slots = [];
    _error = null;
    notifyListeners();
  }
}