from flask import Blueprint, request, jsonify
from flask_jwt_extended import jwt_required, get_jwt
from db.database import execute_query

teacher_bp = Blueprint('teacher', __name__)

def get_teacher_id():
    """Get teacher ID from JWT token"""
    claims = get_jwt()
    return claims.get('teacher_id')

@teacher_bp.route('/my-schedule', methods=['GET'])
@jwt_required()
def get_my_schedule():
    """Get teacher's personal schedule"""
    try:
        teacher_id = get_teacher_id()
        if not teacher_id:
            return jsonify({'error': 'Not a teacher account'}), 403
        
        academic_year = request.args.get('academic_year', '2024-2025')
        
        query = """
            SELECT tt.id, c.course_name, c.course_code, c.course_type,
                   sec.section_name, r.room_number, r.building,
                   ts.day_of_week, ts.start_time, ts.end_time,
                   tt.status
            FROM timetable tt
            JOIN courses c ON tt.course_id = c.id
            JOIN sections sec ON tt.section_id = sec.id
            JOIN rooms r ON tt.room_id = r.id
            JOIN time_slots ts ON tt.time_slot_id = ts.id
            WHERE tt.teacher_id = %s AND tt.academic_year = %s AND tt.status = 'active'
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
        schedule = execute_query(query, (teacher_id, academic_year))
        
        return jsonify({
            'schedule': [dict(s) for s in schedule],
            'academic_year': academic_year
        }), 200
        
    except Exception as e:
        print(f"Error fetching teacher schedule: {e}")
        return jsonify({'error': 'Failed to fetch schedule'}), 500

@teacher_bp.route('/swap-request', methods=['POST'])
@jwt_required()
def create_swap_request():
    """Create a swap request"""
    try:
        teacher_id = get_teacher_id()
        if not teacher_id:
            return jsonify({'error': 'Not a teacher account'}), 403
        
        data = request.get_json()
        
        query = """
            INSERT INTO swap_requests 
            (requesting_teacher_id, timetable_entry_id, requested_time_slot_id, 
             requested_room_id, reason)
            VALUES (%s, %s, %s, %s, %s)
            RETURNING id
        """
        result = execute_query(query,
            (teacher_id, data['timetable_entry_id'], 
             data.get('requested_time_slot_id'), data.get('requested_room_id'),
             data.get('reason')))
        
        return jsonify({
            'message': 'Swap request created successfully',
            'request_id': result[0]['id']
        }), 201
        
    except Exception as e:
        print(f"Error creating swap request: {e}")
        return jsonify({'error': 'Failed to create swap request'}), 500

@teacher_bp.route('/my-swap-requests', methods=['GET'])
@jwt_required()
def get_my_swap_requests():
    """Get teacher's swap requests"""
    try:
        teacher_id = get_teacher_id()
        if not teacher_id:
            return jsonify({'error': 'Not a teacher account'}), 403
        
        query = """
            SELECT sr.id, sr.reason, sr.status, sr.admin_comment, sr.created_at,
                   c.course_name, sec.section_name,
                   ts.day_of_week, ts.start_time, ts.end_time,
                   r.room_number
            FROM swap_requests sr
            JOIN timetable tt ON sr.timetable_entry_id = tt.id
            JOIN courses c ON tt.course_id = c.id
            JOIN sections sec ON tt.section_id = sec.id
            JOIN time_slots ts ON tt.time_slot_id = ts.id
            JOIN rooms r ON tt.room_id = r.id
            WHERE sr.requesting_teacher_id = %s
            ORDER BY sr.created_at DESC
        """
        requests = execute_query(query, (teacher_id,))
        
        return jsonify({'swap_requests': [dict(r) for r in requests]}), 200
        
    except Exception as e:
        print(f"Error fetching swap requests: {e}")
        return jsonify({'error': 'Failed to fetch swap requests'}), 500

@teacher_bp.route('/available-slots', methods=['GET'])
@jwt_required()
def get_available_slots():
    """Get available time slots for swapping"""
    try:
        academic_year = request.args.get('academic_year', '2024-2025')
        
        query = """
            SELECT ts.id, ts.day_of_week, ts.start_time, ts.end_time, ts.slot_number
            FROM time_slots ts
            WHERE ts.id NOT IN (
                SELECT time_slot_id FROM timetable 
                WHERE academic_year = %s AND status = 'active'
            )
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
        slots = execute_query(query, (academic_year,))
        
        return jsonify({'available_slots': [dict(s) for s in slots]}), 200
        
    except Exception as e:
        print(f"Error fetching available slots: {e}")
        return jsonify({'error': 'Failed to fetch available slots'}), 500