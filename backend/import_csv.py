import pandas as pd
from db.database import Database, execute_query, execute_many
from werkzeug.security import generate_password_hash
import sys

def import_students(csv_path):
    """Import students from CSV"""
    try:
        df = pd.read_csv(csv_path)
        print(f"📊 Loading {len(df)} students...")
        
        for _, row in df.iterrows():
            # Create user account
            password_hash = generate_password_hash(str(row.get('password', 'student123')))
            
            user_query = """
                INSERT INTO users (username, password_hash, role, full_name, email)
                VALUES (%s, %s, 'student', %s, %s)
                RETURNING id
            """
            user_result = execute_query(user_query,
                (row['username'], password_hash, row['full_name'], row['email']))
            
            user_id = user_result[0]['id']
            
            # Get section ID
            section_query = "SELECT id FROM sections WHERE section_name = %s"
            section_result = execute_query(section_query, (row['section_name'],))
            section_id = section_result[0]['id'] if section_result else None
            
            # Create student entry
            student_query = """
                INSERT INTO students (user_id, section_id, roll_number, semester)
                VALUES (%s, %s, %s, %s)
            """
            execute_query(student_query,
                (user_id, section_id, row['roll_number'], row['semester']), fetch=False)
        
        print(f"✅ Imported {len(df)} rooms successfully")
        
    except Exception as e:
        print(f"❌ Error importing rooms: {e}")

if __name__ == '__main__':
    Database.initialize()
    
    print("\n🚀 Campus Scheduler - CSV Import Tool\n")
    
    if len(sys.argv) < 3:
        print("Usage: python import_csv.py <type> <csv_path>")
        print("Types: students, teachers, sections, courses, rooms")
        print("Example: python import_csv.py students data/students.csv")
        sys.exit(1)
    
    import_type = sys.argv[1]
    csv_path = sys.argv[2]
    
    if import_type == 'students':
        import_students(csv_path)
    elif import_type == 'teachers':
        import_teachers(csv_path)
    elif import_type == 'sections':
        import_sections(csv_path)
    elif import_type == 'courses':
        import_courses(csv_path)
    elif import_type == 'rooms':
        import_rooms(csv_path)
    else:
        print(f"❌ Unknown type: {import_type}")
        sys.exit(1)
    
    Database.close_all_connections()