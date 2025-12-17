import 'package:flutter/material.dart';
import '../models/user_model.dart';

import 'package:flutter/material.dart';
import '../models/timetable_entry.dart';

class SessionCard extends StatelessWidget {
  final TimetableEntry entry;

  const SessionCard({super.key, required this.entry});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 120,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.blue,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(entry.courseCode ?? '', style: const TextStyle(color: Colors.white)),
          Text(entry.roomName ?? '', style: const TextStyle(color: Colors.white70)),
        ],
      ),
    );
  }
}
