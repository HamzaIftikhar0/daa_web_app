import 'package:flutter/material.dart';
import '../models/timetable_slot.dart';
import '../config/app_theme.dart';
import 'course_card.dart';

class TimetableGrid extends StatelessWidget {
  final List<TimetableSlot> slots;

  const TimetableGrid({Key? key, required this.slots}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (slots.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.calendar_today, size: 80, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'No schedule available',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    final days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday'];
    final timeSlots = _getUniqueTimeSlots();
    
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: SingleChildScrollView(
        child: DataTable(
          headingRowColor: MaterialStateProperty.all(
            AppTheme.primaryColor.withOpacity(0.1),
          ),
          border: TableBorder.all(color: Colors.grey.shade300),
          columns: [
            const DataColumn(
              label: Text(
                'Time',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            ...days.map((day) => DataColumn(
              label: Text(
                day,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            )),
          ],
          rows: timeSlots.map((time) {
            return DataRow(
              cells: [
                DataCell(
                  SizedBox(
                    width: 80,
                    child: Text(
                      time,
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                ),
                ...days.map((day) {
                  final slot = _findSlot(day, time);
                  return DataCell(
                    slot != null
                        ? CourseCard(slot: slot)
                        : const SizedBox(width: 120, height: 80),
                  );
                }),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  List<String> _getUniqueTimeSlots() {
    final times = slots.map((s) => s.timeSlot).toSet().toList();
    times.sort();
    return times;
  }

  TimetableSlot? _findSlot(String day, String time) {
    try {
      return slots.firstWhere(
        (slot) => slot.day == day && slot.timeSlot == time,
      );
    } catch (e) {
      return null;
    }
  }
}
