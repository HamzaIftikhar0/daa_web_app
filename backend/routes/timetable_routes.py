from flask import Blueprint, request, jsonify
from flask_jwt_extended import jwt_required, get_jwt
from db.database import execute_query

timetable_bp = Blueprint('timetable', __name__)

@timetable_bp.route('/view', methods=['GET'])
@jwt_required()
def view_timetable():
    """View timetable based on user role and filters"""
    try:
        claims = get_jwt()
        role = claims.get('role')
        
        academic_year = request.args.get('academic_year', '2024-2025')
        section_id = request.args.get('section_id')
        teacher_id = request.args.get('teacher_id')
        room_id = request.args.get('room_id')
        
        # Base query
        query = """
            SELECT tt.id, c.course_name, c.course_code, c.course_type,
                   sec.section_name, u.full_name as teacher_name,
                   r.room_number, r.building,
                   ts.day_of_week, ts.start_time, ts.end_time,
                   tt.status
            FROM timetable tt
            JOIN courses c ON tt.course_id = c.id
            JOIN sections sec ON tt.section_id = sec.id
            JOIN teachers t ON tt.teacher_id = t.id
            JOIN users u ON t.user_id = u.id
            JOIN rooms r ON tt.room_id = r.id
            JOIN time_slots ts ON tt.time_slot_id = ts.id
            WHERE tt.academic_year = %s
        """
        params = [academic_year]
        
        # Apply filters
        if section_id:
            query += " AND tt.section_id = %s"
            params.append(section_id)
        
        if teacher_id:
            query += " AND tt.teacher_id = %s"
            params.append(teacher_id)
        
        if room_id:
            query += " AND tt.room_id = %s"
            params.append(room_id)
        
        # Role-based filtering
        if role == 'student':
            student_section = claims.get('section_id')
            if student_section:
                query += " AND tt.section_id = %s"
                params.append(student_section)
        
        elif role == 'teacher':
            if not teacher_id:  # If no filter, show only this teacher's classes
                teacher_id = claims.get('teacher_id')
                query += " AND tt.teacher_id = %s"
                params.append(teacher_id)
        
        query += """ 
            ORDER BY 
                CASE ts.day_of_week
                    WHEN 'Monday' THEN 1
                    WHEN 'Tuesday' THEN 2
                    WHEN 'Wednesday' THEN 3
                    WHEN 'Thursday' THEN 4
                    WHEN 'Friday' THEN 5
                END,
                ts.start_time
        """
        
        timetable = execute_query(query, tuple(params))
        
        return jsonify({
            'timetable': [dict(t) for t in timetable],
            'academic_year': academic_year
        }), 200
        
    except Exception as e:
        print(f"Error fetching timetable: {e}")
        return jsonify({'error': 'Failed to fetch timetable'}), 500

@timetable_bp.route('/grid', methods=['GET'])
@jwt_required()
def get_timetable_grid():
    """Get timetable in weekly grid format"""
    try:
        claims = get_jwt()
        role = claims.get('role')
        
        academic_year = request.args.get('academic_year', '2024-2025')
        section_id = request.args.get('section_id')
        teacher_id = request.args.get('teacher_id')
        
        # Build query based on role
        params = [academic_year]
        query = """
            SELECT tt.id, c.course_name, c.course_code, c.course_type,
                   sec.section_name, u.full_name as teacher_name,
                   r.room_number,
                   ts.day_of_week, ts.start_time, ts.end_time, ts.slot_number
            FROM timetable tt
            JOIN courses c ON tt.course_id = c.id
            JOIN sections sec ON tt.section_id = sec.id
            JOIN teachers t ON tt.teacher_id = t.id
            JOIN users u ON t.user_id = u.id
            JOIN rooms r ON tt.room_id = r.id
            JOIN time_slots ts ON tt.time_slot_id = ts.id
            WHERE tt.academic_year = %s AND tt.status = 'active'
        """
        
        if role == 'student':
            section_id = claims.get('section_id')
            query += " AND tt.section_id = %s"
            params.append(section_id)
        elif role == 'teacher':
            teacher_id = claims.get('teacher_id')
            query += " AND tt.teacher_id = %s"
            params.append(teacher_id)
        elif role == 'admin':
            if section_id:
                query += " AND tt.section_id = %s"
                params.append(section_id)
            if teacher_id:
                query += " AND tt.teacher_id = %s"
                params.append(teacher_id)
        
        timetable = execute_query(query, tuple(params))
        
        # Organize into grid format
        grid = {
            'Monday': {},
            'Tuesday': {},
            'Wednesday': {},
            'Thursday': {},
            'Friday': {}
        }
        
        for entry in timetable:
            day = entry['day_of_week']
            slot = entry['slot_number']
            grid[day][slot] = {
                'id': entry['id'],
                'course': entry['course_name'],
                'code': entry['course_code'],
                'type': entry['course_type'],
                'section': entry['section_name'],
                'teacher': entry['teacher_name'],
                'room': entry['room_number'],
                'start_time': str(entry['start_time']),
                'end_time': str(entry['end_time'])
            }
        
        return jsonify({
            'grid': grid,
            'academic_year': academic_year
        }), 200
        
    except Exception as e:
        print(f"Error fetching timetable grid: {e}")
        return jsonify({'error': 'Failed to fetch timetable grid'}), 500

@timetable_bp.route('/time-slots', methods=['GET'])
@jwt_required()
def get_time_slots():
    """Get all time slots"""
    try:
        query = """
            SELECT id, day_of_week, start_time, end_time, slot_number
            FROM time_slots
            ORDER BY 
                CASE day_of_week
                    WHEN 'Monday' THEN 1
                    WHEN 'Tuesday' THEN 2
                    WHEN 'Wednesday' THEN 3
                    WHEN 'Thursday' THEN 4
                    WHEN 'Friday' THEN 5
                END,
                start_time
        """
        slots = execute_query(query)
        
        return jsonify({'time_slots': [dict(s) for s in slots]}), 200
        
    except Exception as e:
        print(f"Error fetching time slots: {e}")
        return jsonify({'error': 'Failed to fetch time slots'}), 500