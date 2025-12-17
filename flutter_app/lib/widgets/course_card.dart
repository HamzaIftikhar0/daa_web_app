import 'package:flutter/material.dart';
import '../models/timetable_slot.dart';
import '../config/app_theme.dart';

class CourseCard extends StatelessWidget {
  final TimetableSlot slot;

  const CourseCard({Key? key, required this.slot}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final color = AppTheme.getCourseColor(slot.courseCode.hashCode);
    
    return Container(
      width: 120,
      height: 80,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        border: Border.all(color: color, width: 2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            slot.courseCode ?? 'N/A',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: color,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            slot.courseName ?? 'Unknown',
            style: const TextStyle(fontSize: 11),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(Icons.room, size: 10, color: Colors.grey.shade600),
              const SizedBox(width: 2),
              Expanded(
                child: Text(
                  slot.roomNumber ?? 'N/A',
                  style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}