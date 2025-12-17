#!/usr/bin/env python3
"""
Database seeding script for Campus Scheduler
Creates test users and sample data
"""

import os
import sys
from werkzeug.security import generate_password_hash
from db.database import Database, init_db, execute_query, execute_many, IS_SQLITE
from dotenv import load_dotenv

load_dotenv()

def create_schema():
    """Create database schema"""
    print("📋 Creating database schema...")
    try:
        init_db()
        print("✅ Schema created successfully\n")
    except Exception as e:
        print(f"⚠️  Schema creation skipped: {e}\n")

def seed_users():
    """Create test users"""
    print("👥 Seeding test users...")
    
    # Hash passwords
    admin_hash = generate_password_hash('admin123')
    teacher_hash = generate_password_hash('teacher123')
    student_hash = generate_password_hash('student123')
    
    # Insert users
    query = """
    INSERT OR IGNORE INTO users (username, email, password_hash, role, full_name) 
    VALUES (?, ?, ?, ?, ?)
    """ if IS_SQLITE else """
    INSERT INTO users (username, email, password_hash, role, full_name) 
    VALUES (%s, %s, %s, %s, %s)
    ON CONFLICT (email) DO NOTHING
    """
    
    users = [
        ('admin', 'admin@example.com', admin_hash, 'admin', 'Administrator'),
        ('teacher1', 'teacher@example.com', teacher_hash, 'teacher', 'Dr. John Smith'),
        ('student1', 'student@example.com', student_hash, 'student', 'Alice Johnson'),
        ('student2', 'student2@example.com', student_hash, 'student', 'Bob Wilson'),
    ]
    
    try:
        if IS_SQLITE:
            conn = Database.get_connection()
            cursor = conn.cursor()
            for user in users:
                cursor.execute(query, user)
            conn.commit()
        else:
            from db.database import execute_many
            execute_many(query, users)
        
        print(f"✅ Created {len(users)} test users:")
        print("  • admin@example.com / admin123")
        print("  • teacher@example.com / teacher123")
        print("  • student@example.com / student123\n")
    except Exception as e:
        print(f"⚠️  User seeding failed: {e}\n")

def seed_rooms():
    """Create test rooms"""
    print("🏛️  Seeding test rooms...")
    
    query = """
    INSERT OR IGNORE INTO rooms (room_number, capacity, floor, room_type)
    VALUES (?, ?, ?, ?)
    """ if IS_SQLITE else """
    INSERT INTO rooms (room_number, capacity, floor, room_type)
    VALUES (%s, %s, %s, %s)
    ON CONFLICT (room_number) DO NOTHING
    """
    
    rooms = [
        ('101', 50, 1, 'classroom'),
        ('102', 50, 1, 'classroom'),
        ('201', 30, 2, 'lab'),
        ('202', 30, 2, 'lab'),
        ('301', 100, 3, 'auditorium'),
    ]
    
    try:
        if IS_SQLITE:
            conn = Database.get_connection()
            cursor = conn.cursor()
            for room in rooms:
                cursor.execute(query, room)
            conn.commit()
        else:
            from db.database import execute_many
            execute_many(query, rooms)
        
        print(f"✅ Created {len(rooms)} test rooms\n")
    except Exception as e:
        print(f"⚠️  Room seeding failed: {e}\n")

def seed_courses():
    """Create test courses"""
    print("📚 Seeding test courses...")
    
    query = """
    INSERT OR IGNORE INTO courses (course_code, course_name, credit_hours, course_type)
    VALUES (?, ?, ?, ?)
    """ if IS_SQLITE else """
    INSERT INTO courses (course_code, course_name, credit_hours, course_type)
    VALUES (%s, %s, %s, %s)
    ON CONFLICT (course_code) DO NOTHING
    """
    
    courses = [
        ('CS101', 'Introduction to Computer Science', 3, 'theory'),
        ('CS201', 'Data Structures', 3, 'theory'),
        ('CS301', 'Database Systems', 3, 'theory'),
        ('CS102', 'Programming Lab', 1, 'lab'),
    ]
    
    try:
        if IS_SQLITE:
            conn = Database.get_connection()
            cursor = conn.cursor()
            for course in courses:
                cursor.execute(query, course)
            conn.commit()
        else:
            from db.database import execute_many
            execute_many(query, courses)
        
        print(f"✅ Created {len(courses)} test courses\n")
    except Exception as e:
        print(f"⚠️  Course seeding failed: {e}\n")

def main():
    """Run all seeding operations"""
    print("\n" + "="*50)
    print("Campus Scheduler - Database Seeding")
    print("="*50 + "\n")
    
    try:
        # Initialize database connection
        Database.initialize()
        
        # Create schema
        create_schema()
        
        # Seed data
        seed_users()
        seed_rooms()
        seed_courses()
        
        print("="*50)
        print("✅ Database seeding completed successfully!")
        print("="*50 + "\n")
        print("You can now login with:")
        print("  • Email: admin@example.com, Password: admin123")
        print("  • Email: teacher@example.com, Password: teacher123")
        print("  • Email: student@example.com, Password: student123\n")
        
    except Exception as e:
        print(f"❌ Seeding failed: {e}")
        sys.exit(1)

if __name__ == '__main__':
    main()
