from flask import Blueprint, request, jsonify
from flask_jwt_extended import jwt_required, get_jwt
from db.database import execute_query

student_bp = Blueprint('student', __name__)

def get_student_info():
    """Get student ID and section ID from JWT token"""
    claims = get_jwt()
    return claims.get('student_id'), claims.get('section_id')

@student_bp.route('/my-timetable', methods=['GET'])
@jwt_required()
def get_my_timetable():
    """Get student's section timetable"""
    try:
        student_id, section_id = get_student_info()
        if not student_id or not section_id:
            return jsonify({'error': 'Not a student account or section not assigned'}), 403
        
        academic_year = request.args.get('academic_year', '2024-2025')
        
        query = """
            SELECT c.course_name, c.course_code, c.course_type,
                   u.full_name as teacher_name,
                   r.room_number, r.building,
                   ts.day_of_week, ts.start_time, ts.end_time
            FROM timetable tt
            JOIN courses c ON tt.course_id = c.id
            JOIN teachers t ON tt.teacher_id = t.id
            JOIN users u ON t.user_id = u.id
            JOIN rooms r ON tt.room_id = r.id
            JOIN time_slots ts ON tt.time_slot_id = ts.id
            WHERE tt.section_id = %s AND tt.academic_year = %s AND tt.status = 'active'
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
        timetable = execute_query(query, (section_id, academic_year))
        
        # Get section info
        section_query = "SELECT section_name, department, semester FROM sections WHERE id = %s"
        section = execute_query(section_query, (section_id,))
        
        return jsonify({
            'timetable': [dict(t) for t in timetable],
            'section': dict(section[0]) if section else None,
            'academic_year': academic_year
        }), 200
        
    except Exception as e:
        print(f"Error fetching student timetable: {e}")
        return jsonify({'error': 'Failed to fetch timetable'}), 500

@student_bp.route('/my-courses', methods=['GET'])
@jwt_required()
def get_my_courses():
    """Get list of courses for student's section"""
    try:
        student_id, section_id = get_student_info()
        if not student_id or not section_id:
            return jsonify({'error': 'Not a student account or section not assigned'}), 403
        
        academic_year = request.args.get('academic_year', '2024-2025')
        
        query = """
            SELECT DISTINCT c.course_code, c.course_name, c.credit_hours, c.course_type,
                   u.full_name as teacher_name
            FROM timetable tt
            JOIN courses c ON tt.course_id = c.id
            JOIN teachers t ON tt.teacher_id = t.id
            JOIN users u ON t.user_id = u.id
            WHERE tt.section_id = %s AND tt.academic_year = %s AND tt.status = 'active'
            ORDER BY c.course_code
        """
        courses = execute_query(query, (section_id, academic_year))
        
        return jsonify({'courses': [dict(c) for c in courses]}), 200
        
    except Exception as e:
        print(f"Error fetching courses: {e}")
        return jsonify({'error': 'Failed to fetch courses'}), 500