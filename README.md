# Campus Scheduler - Timetable Management System

A smart classroom timetable scheduling system with Flutter mobile app, Flask backend API, and real-time synchronization.

## 📁 Project Structure

```
DAA/project/
├── backend/              # Flask REST API
│   ├── app.py           # Main application
│   ├── requirements.txt  # Python dependencies
│   ├── db/              # Database layer
│   ├── routes/          # API endpoints
│   └── .env             # Environment configuration
│
├── flutter_app/         # Flutter cross-platform app
│   ├── lib/             # Dart source code
│   ├── pubspec.yaml     # Flutter dependencies
│   └── build/           # Build outputs
│
└── web/                 # Web interface (optional)
```

## 🚀 Quick Start

### Option 1: Manual Setup (Development)

**Backend:**
```bash
cd backend

# Install dependencies
/home/hamza/devops/projects/Hamza/bin/pip install -r requirements.txt

# Run server
/home/hamza/devops/projects/Hamza/bin/python app.py
```

Server runs on: `http://localhost:5000`

**Frontend:**
```bash
cd flutter_app

# Install dependencies
flutter pub get

# Run on Linux
flutter run -d linux

# Or Web
flutter run -d chrome

# Or build release
flutter build linux --release
```

### Option 2: Docker Setup (Production-Ready)

```bash
# Start all services (backend + PostgreSQL)
docker-compose up -d

# Stop services
docker-compose down

# View logs
docker-compose logs -f backend
```

### Option 3: Automated Setup Script

```bash
bash setup.sh
```

---

## 🔧 Configuration

Edit `.env` file in backend directory:

```env
# Database (SQLite for dev, PostgreSQL for production)
DATABASE_URL=sqlite:///campus_scheduler.db

# Or PostgreSQL:
# DATABASE_URL=postgresql://user:password@localhost:5432/campus_scheduler

# JWT Secret (change this!)
JWT_SECRET_KEY=your-super-secret-key

# Flask
FLASK_ENV=development
FLASK_DEBUG=True
```

---

## 📱 API Endpoints

**Base URL:** `http://localhost:5000`

### Authentication
- `POST /api/auth/login` - User login
- `POST /api/auth/register` - User registration
- `POST /api/auth/logout` - Logout

### Admin
- `GET /api/admin/teachers` - List teachers
- `POST /api/admin/teachers` - Create teacher
- `GET /api/admin/rooms` - List rooms
- `POST /api/timetable/generate` - Generate timetable

### Student
- `GET /api/timetable/student/{id}` - Get student schedule

### Teacher
- `GET /api/timetable/teacher/{id}` - Get teacher schedule
- `POST /api/teacher/swap-request` - Request slot swap

---

## 🛠 Technology Stack

**Backend:**
- Flask 3.0.0
- PostgreSQL / SQLite
- Flask-JWT-Extended 4.5.3
- Flask-CORS 4.0.0
- Psycopg2 (PostgreSQL driver)

**Frontend:**
- Flutter 3.x
- Provider (State Management)
- Shared Preferences (Local Storage)
- HTTP (Networking)

---

## 📊 Users & Roles

- **Admin**: Manage teachers, rooms, and generate timetables
- **Teacher**: View schedule, request slot swaps
- **Student**: View personal schedule

---

## 🗄️ Database

**Development:** SQLite (`campus_scheduler.db`)
**Production:** PostgreSQL (Docker)

### Initialize Database:
```bash
curl -X POST http://localhost:5000/api/init-db
```

---

## 📝 Example Requests

**Login:**
```bash
curl -X POST http://localhost:5000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"username":"admin","password":"admin123"}'
```

**Health Check:**
```bash
curl http://localhost:5000/health
```

**Get Student Timetable:**
```bash
curl http://localhost:5000/api/timetable/student/1 \
  -H "Authorization: Bearer <token>"
```

---

## 🐛 Troubleshooting

**Backend won't start:**
```bash
# Check if port 5000 is in use
lsof -i :5000

# Kill process using port 5000
kill -9 <PID>
```

**Flutter build errors:**
```bash
# Clean and rebuild
flutter clean
flutter pub get
flutter build linux --release
```

**Database connection errors:**
- Ensure PostgreSQL is running (if using it)
- Or stick with SQLite (no setup needed)
- Check `.env` DATABASE_URL is correct

---

## 📞 Support

For issues or questions, check:
1. Backend logs: `tail -f /path/to/backend/app.log`
2. Flutter debug output: `flutter run -v`
3. Database status: PostgreSQL logs

---

## 📅 Version
- **Backend:** 1.0.0
- **Frontend:** 1.0.0+1
- **Last Updated:** December 17, 2025
