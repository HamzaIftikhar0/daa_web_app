from flask import Blueprint, request, jsonify
from flask_jwt_extended import jwt_required, get_jwt
from db.database import execute_query
from werkzeug.security import generate_password_hash

admin_bp = Blueprint('admin', __name__)

def admin_required():
    """Decorator to check if user is admin"""
    claims = get_jwt()
    if claims.get('role') != 'admin':
        return jsonify({'error': 'Admin access required'}), 403
    return None

# Teacher Management
@admin_bp.route('/teachers', methods=['GET'])
@jwt_required()
def get_teachers():
    """Get all teachers"""
    error = admin_required()
    if error:
        return error
    
    try:
        query = """
            SELECT t.id, u.username, u.full_name, u.email, 
                   t.department, t.specialization, t.max_hours_per_week
            FROM teachers t
            JOIN users u ON t.user_id = u.id
            ORDER BY u.full_name
        """
        teachers = execute_query(query)
        return jsonify({'teachers': [dict(t) for t in teachers]}), 200
    except Exception as e:
        print(f"Error fetching teachers: {e}")
        return jsonify({'error': 'Failed to fetch teachers'}), 500

@admin_bp.route('/teachers', methods=['POST'])
@jwt_required()
def add_teacher():
    """Add new teacher"""
    error = admin_required()
    if error:
        return error
    
    try:
        data = request.get_json()
        
        # Create user account
        password_hash = generate_password_hash(data.get('password', 'teacher123'))
        user_query = """
            INSERT INTO users (username, password_hash, role, full_name, email)
            VALUES (%s, %s, 'teacher', %s, %s)
            RETURNING id
        """
        user_result = execute_query(user_query,
            (data['username'], password_hash, data['full_name'], data['email']))
        
        user_id = user_result[0]['id']
        
        # Create teacher entry
        teacher_query = """
            INSERT INTO teachers (user_id, department, specialization, max_hours_per_week)
            VALUES (%s, %s, %s, %s)
            RETURNING id
        """
        teacher_result = execute_query(teacher_query,
            (user_id, data.get('department'), data.get('specialization'), 
             data.get('max_hours_per_week', 20)))
        
        return jsonify({
            'message': 'Teacher added successfully',
            'teacher_id': teacher_result[0]['id']
        }), 201
        
    except Exception as e:
        print(f"Error adding teacher: {e}")
        return jsonify({'error': 'Failed to add teacher'}), 500

@admin_bp.route('/teachers/<int:teacher_id>', methods=['PUT'])
@jwt_required()
def update_teacher(teacher_id):
    """Update teacher information"""
    error = admin_required()
    if error:
        return error
    
    try:
        data = request.get_json()
        query = """
            UPDATE teachers SET
                department = COALESCE(%s, department),
                specialization = COALESCE(%s, specialization),
                max_hours_per_week = COALESCE(%s, max_hours_per_week)
            WHERE id = %s
        """
        execute_query(query,
            (data.get('department'), data.get('specialization'),
             data.get('max_hours_per_week'), teacher_id), fetch=False)
        
        return jsonify({'message': 'Teacher updated successfully'}), 200
    except Exception as e:
        print(f"Error updating teacher: {e}")
        return jsonify({'error': 'Failed to update teacher'}), 500

@admin_bp.route('/teachers/<int:teacher_id>', methods=['DELETE'])
@jwt_required()
def delete_teacher(teacher_id):
    """Delete teacher"""
    error = admin_required()
    if error:
        return error
    
    try:
        query = "DELETE FROM teachers WHERE id = %s"
        execute_query(query, (teacher_id,), fetch=False)
        return jsonify({'message': 'Teacher deleted successfully'}), 200
    except Exception as e:
        print(f"Error deleting teacher: {e}")
        return jsonify({'error': 'Failed to delete teacher'}), 500

# Room Management
@admin_bp.route('/rooms', methods=['GET'])
@jwt_required()
def get_rooms():
    """Get all rooms"""
    error = admin_required()
    if error:
        return error
    
    try:
        query = """
            SELECT id, room_number, room_type, capacity, building, floor
            FROM rooms
            ORDER BY building, floor, room_number
        """
        rooms = execute_query(query)
        return jsonify({'rooms': [dict(r) for r in rooms]}), 200
    except Exception as e:
        print(f"Error fetching rooms: {e}")
        return jsonify({'error': 'Failed to fetch rooms'}), 500

@admin_bp.route('/rooms', methods=['POST'])
@jwt_required()
def add_room():
    """Add new room"""
    error = admin_required()
    if error:
        return error
    
    try:
        data = request.get_json()
        query = """
            INSERT INTO rooms (room_number, room_type, capacity, building, floor)
            VALUES (%s, %s, %s, %s, %s)
            RETURNING id
        """
        result = execute_query(query,
            (data['room_number'], data['room_type'], data['capacity'],
             data.get('building'), data.get('floor')))
        
        return jsonify({
            'message': 'Room added successfully',
            'room_id': result[0]['id']
        }), 201
        
    except Exception as e:
        print(f"Error adding room: {e}")
        return jsonify({'error': 'Failed to add room'}), 500

@admin_bp.route('/rooms/<int:room_id>', methods=['PUT'])
@jwt_required()
def update_room(room_id):
    """Update room information"""
    error = admin_required()
    if error:
        return error
    
    try:
        data = request.get_json()
        query = """
            UPDATE rooms SET
                room_number = COALESCE(%s, room_number),
                room_type = COALESCE(%s, room_type),
                capacity = COALESCE(%s, capacity),
                building = COALESCE(%s, building),
                floor = COALESCE(%s, floor)
            WHERE id = %s
        """
        execute_query(query,
            (data.get('room_number'), data.get('room_type'), data.get('capacity'),
             data.get('building'), data.get('floor'), room_id), fetch=False)
        
        return jsonify({'message': 'Room updated successfully'}), 200
    except Exception as e:
        print(f"Error updating room: {e}")
        return jsonify({'error': 'Failed to update room'}), 500

@admin_bp.route('/rooms/<int:room_id>', methods=['DELETE'])
@jwt_required()
def delete_room(room_id):
    """Delete room"""
    error = admin_required()
    if error:
        return error
    
    try:
        query = "DELETE FROM rooms WHERE id = %s"
        execute_query(query, (room_id,), fetch=False)
        return jsonify({'message': 'Room deleted successfully'}), 200
    except Exception as e:
        print(f"Error deleting room: {e}")
        return jsonify({'error': 'Failed to delete room'}), 500

# Course Management
@admin_bp.route('/courses', methods=['GET'])
@jwt_required()
def get_courses():
    """Get all courses"""
    error = admin_required()
    if error:
        return error
    
    try:
        query = """
            SELECT id, course_code, course_name, credit_hours, 
                   course_type, department, semester
            FROM courses
            ORDER BY department, semester, course_code
        """
        courses = execute_query(query)
        return jsonify({'courses': [dict(c) for c in courses]}), 200
    except Exception as e:
        print(f"Error fetching courses: {e}")
        return jsonify({'error': 'Failed to fetch courses'}), 500

@admin_bp.route('/courses', methods=['POST'])
@jwt_required()
def add_course():
    """Add new course"""
    error = admin_required()
    if error:
        return error
    
    try:
        data = request.get_json()
        query = """
            INSERT INTO courses (course_code, course_name, credit_hours, 
                               course_type, department, semester)
            VALUES (%s, %s, %s, %s, %s, %s)
            RETURNING id
        """
        result = execute_query(query,
            (data['course_code'], data['course_name'], data['credit_hours'],
             data['course_type'], data.get('department'), data.get('semester')))
        
        return jsonify({
            'message': 'Course added successfully',
            'course_id': result[0]['id']
        }), 201
        
    except Exception as e:
        print(f"Error adding course: {e}")
        return jsonify({'error': 'Failed to add course'}), 500

# Section Management
@admin_bp.route('/sections', methods=['GET'])
@jwt_required()
def get_sections():
    """Get all sections"""
    error = admin_required()
    if error:
        return error
    
    try:
        query = """
            SELECT id, section_name, department, semester, student_count
            FROM sections
            ORDER BY department, semester, section_name
        """
        sections = execute_query(query)
        return jsonify({'sections': [dict(s) for s in sections]}), 200
    except Exception as e:
        print(f"Error fetching sections: {e}")
        return jsonify({'error': 'Failed to fetch sections'}), 500

@admin_bp.route('/sections', methods=['POST'])
@jwt_required()
def add_section():
    """Add new section"""
    error = admin_required()
    if error:
        return error
    
    try:
        data = request.get_json()
        query = """
            INSERT INTO sections (section_name, department, semester, student_count)
            VALUES (%s, %s, %s, %s)
            RETURNING id
        """
        result = execute_query(query,
            (data['section_name'], data.get('department'), 
             data.get('semester'), data.get('student_count', 0)))
        
        return jsonify({
            'message': 'Section added successfully',
            'section_id': result[0]['id']
        }), 201
        
    except Exception as e:
        print(f"Error adding section: {e}")
        return jsonify({'error': 'Failed to add section'}), 500

# Swap Request Management
@admin_bp.route('/swap-requests', methods=['GET'])
@jwt_required()
def get_swap_requests():
    """Get all pending swap requests"""
    error = admin_required()
    if error:
        return error
    
    try:
        query = """
            SELECT sr.id, sr.reason, sr.status, sr.created_at,
                   u.full_name as teacher_name,
                   c.course_name, sec.section_name,
                   ts.day_of_week, ts.start_time, ts.end_time,
                   r.room_number
            FROM swap_requests sr
            JOIN teachers t ON sr.requesting_teacher_id = t.id
            JOIN users u ON t.user_id = u.id
            JOIN timetable tt ON sr.timetable_entry_id = tt.id
            JOIN courses c ON tt.course_id = c.id
            JOIN sections sec ON tt.section_id = sec.id
            JOIN time_slots ts ON tt.time_slot_id = ts.id
            JOIN rooms r ON tt.room_id = r.id
            WHERE sr.status = 'pending'
            ORDER BY sr.created_at DESC
        """
        requests = execute_query(query)
        return jsonify({'swap_requests': [dict(r) for r in requests]}), 200
    except Exception as e:
        print(f"Error fetching swap requests: {e}")
        return jsonify({'error': 'Failed to fetch swap requests'}), 500

@admin_bp.route('/swap-requests/<int:request_id>/approve', methods=['POST'])
@jwt_required()
def approve_swap_request(request_id):
    """Approve swap request"""
    error = admin_required()
    if error:
        return error
    
    try:
        data = request.get_json()
        query = """
            UPDATE swap_requests
            SET status = 'approved',
                admin_comment = %s,
                updated_at = CURRENT_TIMESTAMP
            WHERE id = %s
        """
        execute_query(query, (data.get('comment'), request_id), fetch=False)
        
        return jsonify({'message': 'Swap request approved'}), 200
    except Exception as e:
        print(f"Error approving swap: {e}")
        return jsonify({'error': 'Failed to approve swap request'}), 500

@admin_bp.route('/swap-requests/<int:request_id>/reject', methods=['POST'])
@jwt_required()
def reject_swap_request(request_id):
    """Reject swap request"""
    error = admin_required()
    if error:
        return error
    
    try:
        data = request.get_json()
        query = """
            UPDATE swap_requests
            SET status = 'rejected',
                admin_comment = %s,
                updated_at = CURRENT_TIMESTAMP
            WHERE id = %s
        """
        execute_query(query, (data.get('comment'), request_id), fetch=False)
        
        return jsonify({'message': 'Swap request rejected'}), 200
    except Exception as e:
        print(f"Error rejecting swap: {e}")
        return jsonify({'error': 'Failed to reject swap request'}), 500