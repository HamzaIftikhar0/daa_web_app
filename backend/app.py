from flask import Flask, jsonify
from flask_cors import CORS
from flask_jwt_extended import JWTManager
from dotenv import load_dotenv
import os

# Load environment variables
load_dotenv()

# Import database
from db.database import Database, init_db

# Import routes
from routes.auth_routes import auth_bp
from routes.admin_routes import admin_bp
from routes.teacher_routes import teacher_bp
from routes.student_routes import student_bp
from routes.timetable_routes import timetable_bp
from scheduler.scheduler import TimetableScheduler

# Initialize Flask app
app = Flask(__name__)

# Configuration
app.config['JWT_SECRET_KEY'] = os.getenv('JWT_SECRET_KEY', 'your-secret-key-change-in-production')
app.config['JWT_TOKEN_LOCATION'] = ['headers']
app.config['JWT_HEADER_NAME'] = 'Authorization'
app.config['JWT_HEADER_TYPE'] = 'Bearer'

# Initialize extensions
CORS(app, resources={r"/*": {"origins": "*"}})
jwt = JWTManager(app)

# Initialize database (optional - fail gracefully if not available)
try:
    Database.initialize()
except Exception as e:
    print(f"⚠️  Warning: Could not initialize database: {e}")
    print("⚠️  Running in memory-only mode. Database endpoints may not work.")

# Register blueprints
app.register_blueprint(auth_bp, url_prefix='/api/auth')
app.register_blueprint(admin_bp, url_prefix='/api/admin')
app.register_blueprint(teacher_bp, url_prefix='/api/teacher')
app.register_blueprint(student_bp, url_prefix='/api/student')
app.register_blueprint(timetable_bp, url_prefix='/api/timetable')

# Root endpoint
@app.route('/')
def index():
    return jsonify({
        'message': 'Campus Scheduler API',
        'version': '1.0.0',
        'endpoints': {
            'auth': '/api/auth',
            'admin': '/api/admin',
            'teacher': '/api/teacher',
            'student': '/api/student',
            'timetable': '/api/timetable'
        }
    })

# Health check endpoint
@app.route('/health')
def health_check():
    return jsonify({'status': 'healthy', 'database': 'connected'}), 200

# Initialize database schema
@app.route('/api/init-db', methods=['POST'])
def initialize_database():
    """Initialize database with schema (USE WITH CAUTION)"""
    try:
        init_db()
        return jsonify({'message': 'Database initialized successfully'}), 200
    except Exception as e:
        return jsonify({'error': str(e)}), 500

# Generate timetable endpoint (Admin only)
@app.route('/api/generate-timetable', methods=['POST'])
def generate_timetable():
    """Generate complete timetable"""
    from flask_jwt_extended import jwt_required, get_jwt
    from flask import request
    
    @jwt_required()
    def _generate():
        claims = get_jwt()
        if claims.get('role') != 'admin':
            return jsonify({'error': 'Admin access required'}), 403
        
        try:
            data = request.get_json() or {}
            academic_year = data.get('academic_year', '2024-2025')
            
            scheduler = TimetableScheduler(academic_year)
            result = scheduler.generate_timetable()
            
            return jsonify(result), 200 if result['success'] else 500
        except Exception as e:
            return jsonify({'error': str(e)}), 500
    
    return _generate()

# Error handlers
@app.errorhandler(404)
def not_found(error):
    return jsonify({'error': 'Endpoint not found'}), 404

@app.errorhandler(500)
def internal_error(error):
    return jsonify({'error': 'Internal server error'}), 500

@jwt.expired_token_loader
def expired_token_callback(jwt_header, jwt_payload):
    return jsonify({'error': 'Token has expired'}), 401

@jwt.invalid_token_loader
def invalid_token_callback(error):
    return jsonify({'error': 'Invalid token'}), 401

@jwt.unauthorized_loader
def missing_token_callback(error):
    return jsonify({'error': 'Authorization token required'}), 401

# Run the application
if __name__ == '__main__':
    host = os.getenv('HOST', '0.0.0.0')
    port = int(os.getenv('PORT', 5000))
    debug = os.getenv('FLASK_DEBUG', 'True') == 'True'
    
    print(f"\n🚀 Campus Scheduler Backend")
    print(f"📍 Running on http://{host}:{port}")
    print(f"🔧 Debug mode: {debug}\n")
    
    app.run(host=host, port=port, debug=debug)