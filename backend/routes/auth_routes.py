from flask import Blueprint, request, jsonify
from flask_jwt_extended import create_access_token, jwt_required, get_jwt_identity
from werkzeug.security import generate_password_hash, check_password_hash
from db.database import execute_query
from datetime import timedelta

auth_bp = Blueprint('auth', __name__)

@auth_bp.route('/login', methods=['POST'])
def login():
    """User login endpoint - returns JWT token"""
    try:
        data = request.get_json()
        username = data.get('username')
        password = data.get('password')
        
        if not username or not password:
            return jsonify({'error': 'Username and password required'}), 400
        
        # Get user from database
        query = """
            SELECT u.id, u.username, u.password_hash, u.role, u.full_name, u.email,
                   t.id as teacher_id, s.id as student_id, s.section_id
            FROM users u
            LEFT JOIN teachers t ON u.id = t.user_id
            LEFT JOIN students s ON u.id = s.user_id
            WHERE u.username = %s
        """
        result = execute_query(query, (username,))
        
        if not result:
            return jsonify({'error': 'Invalid credentials'}), 401
        
        user = result[0]
        
        # Verify password
        if not check_password_hash(user['password_hash'], password):
            return jsonify({'error': 'Invalid credentials'}), 401
        
        # Create JWT token with user info
        additional_claims = {
            'role': user['role'],
            'full_name': user['full_name'],
            'email': user['email']
        }
        
        # Add role-specific IDs
        if user['role'] == 'teacher' and user['teacher_id']:
            additional_claims['teacher_id'] = user['teacher_id']
        elif user['role'] == 'student' and user['student_id']:
            additional_claims['student_id'] = user['student_id']
            additional_claims['section_id'] = user['section_id']
        
        access_token = create_access_token(
            identity=user['id'],
            additional_claims=additional_claims,
            expires_delta=timedelta(days=7)
        )
        
        return jsonify({
            'message': 'Login successful',
            'access_token': access_token,
            'user': {
                'id': user['id'],
                'username': user['username'],
                'role': user['role'],
                'full_name': user['full_name'],
                'email': user['email']
            }
        }), 200
        
    except Exception as e:
        print(f"Login error: {e}")
        return jsonify({'error': 'Login failed'}), 500

@auth_bp.route('/register', methods=['POST'])
def register():
    """Register new user"""
    try:
        data = request.get_json()
        
        # Validate required fields
        required_fields = ['username', 'password', 'role', 'full_name', 'email']
        for field in required_fields:
            if not data.get(field):
                return jsonify({'error': f'{field} is required'}), 400
        
        # Validate role
        if data['role'] not in ['admin', 'teacher', 'student']:
            return jsonify({'error': 'Invalid role'}), 400
        
        # Hash password
        password_hash = generate_password_hash(data['password'])
        
        # Insert user
        query = """
            INSERT INTO users (username, password_hash, role, full_name, email)
            VALUES (%s, %s, %s, %s, %s)
            RETURNING id
        """
        result = execute_query(query, 
            (data['username'], password_hash, data['role'], data['full_name'], data['email']))
        
        user_id = result[0]['id']
        
        # Create role-specific entry
        if data['role'] == 'teacher':
            teacher_query = """
                INSERT INTO teachers (user_id, department, specialization)
                VALUES (%s, %s, %s)
            """
            execute_query(teacher_query, 
                (user_id, data.get('department'), data.get('specialization')), fetch=False)
        
        elif data['role'] == 'student':
            student_query = """
                INSERT INTO students (user_id, section_id, roll_number, semester)
                VALUES (%s, %s, %s, %s)
            """
            execute_query(student_query,
                (user_id, data.get('section_id'), data.get('roll_number'), data.get('semester')), fetch=False)
        
        return jsonify({'message': 'User registered successfully', 'user_id': user_id}), 201
        
    except Exception as e:
        print(f"Registration error: {e}")
        return jsonify({'error': 'Registration failed'}), 500

@auth_bp.route('/profile', methods=['GET'])
@jwt_required()
def get_profile():
    """Get current user profile"""
    try:
        user_id = get_jwt_identity()
        
        query = """
            SELECT u.id, u.username, u.role, u.full_name, u.email,
                   t.id as teacher_id, t.department as teacher_dept, t.specialization,
                   s.id as student_id, s.section_id, s.roll_number, s.semester,
                   sec.section_name
            FROM users u
            LEFT JOIN teachers t ON u.id = t.user_id
            LEFT JOIN students s ON u.id = s.user_id
            LEFT JOIN sections sec ON s.section_id = sec.id
            WHERE u.id = %s
        """
        result = execute_query(query, (user_id,))
        
        if not result:
            return jsonify({'error': 'User not found'}), 404
        
        return jsonify({'profile': dict(result[0])}), 200
        
    except Exception as e:
        print(f"Profile fetch error: {e}")
        return jsonify({'error': 'Failed to fetch profile'}), 500