-- Campus Scheduler Database Schema

-- Users Table (Unified table for all user types)
CREATE TABLE IF NOT EXISTS users (
    id SERIAL PRIMARY KEY,
    username VARCHAR(100) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    role VARCHAR(20) NOT NULL CHECK (role IN ('admin', 'teacher', 'student')),
    full_name VARCHAR(200) NOT NULL,
    email VARCHAR(200) UNIQUE NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Teachers Table (Extended info for teachers)
CREATE TABLE IF NOT EXISTS teachers (
    id SERIAL PRIMARY KEY,
    user_id INTEGER UNIQUE REFERENCES users(id) ON DELETE CASCADE,
    department VARCHAR(100),
    specialization VARCHAR(200),
    max_hours_per_week INTEGER DEFAULT 20,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Students Table (Extended info for students)
CREATE TABLE IF NOT EXISTS students (
    id SERIAL PRIMARY KEY,
    user_id INTEGER UNIQUE REFERENCES users(id) ON DELETE CASCADE,
    section_id INTEGER,
    roll_number VARCHAR(50) UNIQUE,
    semester INTEGER,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Sections Table (Class sections like CS-1A, CS-1B)
CREATE TABLE IF NOT EXISTS sections (
    id SERIAL PRIMARY KEY,
    section_name VARCHAR(50) UNIQUE NOT NULL,
    department VARCHAR(100),
    semester INTEGER,
    student_count INTEGER DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Courses Table
CREATE TABLE IF NOT EXISTS courses (
    id SERIAL PRIMARY KEY,
    course_code VARCHAR(20) UNIQUE NOT NULL,
    course_name VARCHAR(200) NOT NULL,
    credit_hours INTEGER NOT NULL,
    course_type VARCHAR(20) CHECK (course_type IN ('theory', 'lab')),
    department VARCHAR(100),
    semester INTEGER,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Rooms Table
CREATE TABLE IF NOT EXISTS rooms (
    id SERIAL PRIMARY KEY,
    room_number VARCHAR(50) UNIQUE NOT NULL,
    room_type VARCHAR(20) CHECK (room_type IN ('classroom', 'lab')),
    capacity INTEGER NOT NULL,
    building VARCHAR(100),
    floor INTEGER,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Time Slots Table
CREATE TABLE IF NOT EXISTS time_slots (
    id SERIAL PRIMARY KEY,
    day_of_week VARCHAR(10) NOT NULL CHECK (day_of_week IN ('Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday')),
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,
    slot_number INTEGER,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(day_of_week, start_time)
);

-- Timetable Table (Main schedule)
CREATE TABLE IF NOT EXISTS timetable (
    id SERIAL PRIMARY KEY,
    section_id INTEGER REFERENCES sections(id) ON DELETE CASCADE,
    course_id INTEGER REFERENCES courses(id) ON DELETE CASCADE,
    teacher_id INTEGER REFERENCES teachers(id) ON DELETE CASCADE,
    room_id INTEGER REFERENCES rooms(id) ON DELETE CASCADE,
    time_slot_id INTEGER REFERENCES time_slots(id) ON DELETE CASCADE,
    academic_year VARCHAR(20),
    status VARCHAR(20) DEFAULT 'active' CHECK (status IN ('active', 'cancelled', 'swapped')),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(room_id, time_slot_id, academic_year),
    UNIQUE(teacher_id, time_slot_id, academic_year),
    UNIQUE(section_id, time_slot_id, academic_year)
);

-- Swap Requests Table (For teacher swap functionality)
CREATE TABLE IF NOT EXISTS swap_requests (
    id SERIAL PRIMARY KEY,
    requesting_teacher_id INTEGER REFERENCES teachers(id) ON DELETE CASCADE,
    timetable_entry_id INTEGER REFERENCES timetable(id) ON DELETE CASCADE,
    requested_time_slot_id INTEGER,
    requested_room_id INTEGER,
    reason TEXT,
    status VARCHAR(20) DEFAULT 'pending' CHECK (status IN ('pending', 'approved', 'rejected')),
    admin_comment TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Insert default time slots (8 AM to 5 PM, 1-hour slots)
INSERT INTO time_slots (day_of_week, start_time, end_time, slot_number) VALUES
('Monday', '08:00', '09:00', 1),
('Monday', '09:00', '10:00', 2),
('Monday', '10:00', '11:00', 3),
('Monday', '11:00', '12:00', 4),
('Monday', '12:00', '13:00', 5),
('Monday', '13:00', '14:00', 6),
('Monday', '14:00', '15:00', 7),
('Monday', '15:00', '16:00', 8),
('Monday', '16:00', '17:00', 9),
('Tuesday', '08:00', '09:00', 1),
('Tuesday', '09:00', '10:00', 2),
('Tuesday', '10:00', '11:00', 3),
('Tuesday', '11:00', '12:00', 4),
('Tuesday', '12:00', '13:00', 5),
('Tuesday', '13:00', '14:00', 6),
('Tuesday', '14:00', '15:00', 7),
('Tuesday', '15:00', '16:00', 8),
('Tuesday', '16:00', '17:00', 9),
('Wednesday', '08:00', '09:00', 1),
('Wednesday', '09:00', '10:00', 2),
('Wednesday', '10:00', '11:00', 3),
('Wednesday', '11:00', '12:00', 4),
('Wednesday', '12:00', '13:00', 5),
('Wednesday', '13:00', '14:00', 6),
('Wednesday', '14:00', '15:00', 7),
('Wednesday', '15:00', '16:00', 8),
('Wednesday', '16:00', '17:00', 9),
('Thursday', '08:00', '09:00', 1),
('Thursday', '09:00', '10:00', 2),
('Thursday', '10:00', '11:00', 3),
('Thursday', '11:00', '12:00', 4),
('Thursday', '12:00', '13:00', 5),
('Thursday', '13:00', '14:00', 6),
('Thursday', '14:00', '15:00', 7),
('Thursday', '15:00', '16:00', 8),
('Thursday', '16:00', '17:00', 9),
('Friday', '08:00', '09:00', 1),
('Friday', '09:00', '10:00', 2),
('Friday', '10:00', '11:00', 3),
('Friday', '11:00', '12:00', 4),
('Friday', '12:00', '13:00', 5),
('Friday', '13:00', '14:00', 6),
('Friday', '14:00', '15:00', 7),
('Friday', '15:00', '16:00', 8),
('Friday', '16:00', '17:00', 9)
ON CONFLICT DO NOTHING;