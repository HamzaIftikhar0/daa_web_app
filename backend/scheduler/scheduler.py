from db.database import execute_query
import random

class TimetableScheduler:
    """Intelligent timetable scheduling algorithm"""
    
    def __init__(self, academic_year='2024-2025'):
        self.academic_year = academic_year
        self.conflicts = []
    
    def generate_timetable(self):
        """Main function to generate complete timetable"""
        try:
            # Clear existing timetable for this academic year
            self.clear_existing_timetable()
            
            # Get all necessary data
            sections = self.get_sections()
            courses = self.get_courses()
            teachers = self.get_teachers()
            rooms = self.get_rooms()
            time_slots = self.get_time_slots()
            
            scheduled_entries = []
            
            # For each section, schedule all their courses
            for section in sections:
                section_courses = [c for c in courses if c['semester'] == section['semester']]
                
                for course in section_courses:
                    # Find suitable teacher
                    teacher = self.find_suitable_teacher(course, teachers)
                    if not teacher:
                        self.conflicts.append(f"No teacher available for {course['course_code']}")
                        continue
                    
                    # Determine number of slots needed based on credit hours
                    slots_needed = course['credit_hours']
                    
                    # Find suitable room
                    room = self.find_suitable_room(course, section, rooms)
                    if not room:
                        self.conflicts.append(f"No room available for {course['course_code']}")
                        continue
                    
                    # Schedule the required number of slots
                    for _ in range(slots_needed):
                        time_slot = self.find_available_slot(
                            section, teacher, room, time_slots, scheduled_entries
                        )
                        
                        if time_slot:
                            entry = {
                                'section_id': section['id'],
                                'course_id': course['id'],
                                'teacher_id': teacher['id'],
                                'room_id': room['id'],
                                'time_slot_id': time_slot['id'],
                                'academic_year': self.academic_year
                            }
                            scheduled_entries.append(entry)
                        else:
                            self.conflicts.append(
                                f"No time slot available for {course['course_code']} in {section['section_name']}"
                            )
            
            # Save to database
            if scheduled_entries:
                self.save_timetable(scheduled_entries)
            
            return {
                'success': True,
                'entries_created': len(scheduled_entries),
                'conflicts': self.conflicts
            }
            
        except Exception as e:
            print(f"Scheduling error: {e}")
            return {
                'success': False,
                'error': str(e),
                'conflicts': self.conflicts
            }
    
    def clear_existing_timetable(self):
        """Remove existing timetable for the academic year"""
        query = "DELETE FROM timetable WHERE academic_year = %s"
        execute_query(query, (self.academic_year,), fetch=False)
    
    def get_sections(self):
        """Get all sections"""
        query = "SELECT id, section_name, department, semester, student_count FROM sections"
        return [dict(s) for s in execute_query(query)]
    
    def get_courses(self):
        """Get all courses"""
        query = "SELECT id, course_code, course_name, credit_hours, course_type, department, semester FROM courses"
        return [dict(c) for c in execute_query(query)]
    
    def get_teachers(self):
        """Get all teachers"""
        query = """
            SELECT t.id, t.department, t.specialization, t.max_hours_per_week,
                   u.full_name
            FROM teachers t
            JOIN users u ON t.user_id = u.id
        """
        return [dict(t) for t in execute_query(query)]
    
    def get_rooms(self):
        """Get all rooms"""
        query = "SELECT id, room_number, room_type, capacity FROM rooms"
        return [dict(r) for r in execute_query(query)]
    
    def get_time_slots(self):
        """Get all time slots"""
        query = "SELECT id, day_of_week, start_time, end_time, slot_number FROM time_slots"
        return [dict(ts) for ts in execute_query(query)]
    
    def find_suitable_teacher(self, course, teachers):
        """Find a teacher suitable for the course"""
        # Prefer teachers from same department with matching specialization
        suitable = [t for t in teachers 
                   if t['department'] == course['department']]
        
        if not suitable:
            suitable = teachers  # Fallback to any teacher
        
        return random.choice(suitable) if suitable else None
    
    def find_suitable_room(self, course, section, rooms):
        """Find a room suitable for the course and section size"""
        # Labs need lab rooms, theory needs classrooms
        required_type = 'lab' if course['course_type'] == 'lab' else 'classroom'
        
        suitable = [r for r in rooms 
                   if r['room_type'] == required_type 
                   and r['capacity'] >= section['student_count']]
        
        return random.choice(suitable) if suitable else None
    
    def find_available_slot(self, section, teacher, room, time_slots, scheduled_entries):
        """Find an available time slot with no conflicts"""
        # Shuffle to add randomness
        available_slots = time_slots.copy()
        random.shuffle(available_slots)
        
        for slot in available_slots:
            # Check if slot is already used
            if self.has_conflict(section, teacher, room, slot, scheduled_entries):
                continue
            
            return slot
        
        return None
    
    def has_conflict(self, section, teacher, room, time_slot, scheduled_entries):
        """Check if scheduling this slot creates a conflict"""
        for entry in scheduled_entries:
            if entry['time_slot_id'] == time_slot['id']:
                # Same time slot - check for conflicts
                if (entry['section_id'] == section['id'] or
                    entry['teacher_id'] == teacher['id'] or
                    entry['room_id'] == room['id']):
                    return True
        return False
    
    def save_timetable(self, entries):
        """Save timetable entries to database"""
        query = """
            INSERT INTO timetable (section_id, course_id, teacher_id, room_id, 
                                 time_slot_id, academic_year, status)
            VALUES (%s, %s, %s, %s, %s, %s, 'active')
        """
        
        params_list = [
            (e['section_id'], e['course_id'], e['teacher_id'], 
             e['room_id'], e['time_slot_id'], e['academic_year'])
            for e in entries
        ]
        
        from db.database import execute_many
        execute_many(query, params_list)