# Campus Scheduler - Workbench Setup Guide

## Quick Start

### 1️⃣ Single Command Startup (Recommended)

```bash
bash /home/hamza/devops/projects/DAA/project/start-dev.sh
```

This starts both backend API and Flutter frontend simultaneously.

---

## 2️⃣ Manual Setup

### Terminal 1 - Start Backend API

```bash
cd /home/hamza/devops/projects/DAA/project/backend
/home/hamza/devops/projects/Hamza/bin/python app.py
```

Expected output:
```
 * Running on http://127.0.0.1:5000
```

### Terminal 2 - Start Frontend (Flutter Desktop)

```bash
cd /home/hamza/devops/projects/DAA/project/flutter_app
flutter run -d linux
```

Expected output:
```
Launching lib/main.dart on Linux in debug mode...
✓ Built build/linux/x64/debug/bundle/flutter_app
```

---

## 3️⃣ Docker Deployment (Production)

```bash
cd /home/hamza/devops/projects/DAA/project
docker-compose up -d
```

Services will be available at:
- **Backend API**: http://localhost:5000
- **PostgreSQL**: localhost:5432

---

## Test the Setup

### Check Backend Health

```bash
curl http://localhost:5000/health
```

### Login to App

- **Admin**: admin@example.com / admin123
- **Teacher**: teacher@example.com / teacher123  
- **Student**: student@example.com / student123

---

## Project Structure

```
/home/hamza/devops/projects/DAA/project/
├── backend/                    # Flask REST API
│   ├── app.py                 # Main application
│   ├── .env                   # Configuration
│   └── requirements.txt        # Python dependencies
│
├── flutter_app/               # Flutter Desktop App
│   ├── lib/
│   │   ├── main.dart         # App entry point
│   │   ├── screens/          # UI screens
│   │   ├── services/         # API & storage services
│   │   ├── providers/        # State management
│   │   ├── models/           # Data models
│   │   ├── widgets/          # Reusable UI components
│   │   └── config/           # Configuration
│   └── pubspec.yaml          # Flutter dependencies
│
├── docker-compose.yml        # Production infrastructure
├── setup.sh                  # Automated setup script
├── start-dev.sh             # Development startup script
└── README.md                # Full documentation
```

---

## Environment Variables

Edit `/home/hamza/devops/projects/DAA/project/backend/.env`:

```env
FLASK_ENV=development
FLASK_DEBUG=True
DATABASE_URL=sqlite:///campus_scheduler.db
JWT_SECRET_KEY=your-secret-key-here
```

---

## Troubleshooting

### Backend won't start
- Check if port 5000 is in use: `lsof -i :5000`
- Kill process if needed: `kill -9 <PID>`

### Flutter app crashes
- Make sure backend is running first
- Check Flutter installation: `flutter --version`
- Update dependencies: `flutter pub get`

### Port conflicts
- Backend uses **5000** - change in `app.py` if needed
- Flutter uses **5901** (for VSCode preview) - normally not an issue

---

## Available Endpoints

| Endpoint | Method | Purpose |
|----------|--------|---------|
| `/health` | GET | Health check |
| `/api/auth/login` | POST | User authentication |
| `/api/auth/register` | POST | Create new account |
| `/api/timetable` | GET | Get user timetable |
| `/api/admin/generate-timetable` | POST | Generate schedule |

---

## Development Workflow

1. **Backend changes**: Restart Flask server (auto-reload enabled)
2. **Frontend changes**: Hot reload in Flutter (`r` key)
3. **Database changes**: Update `.env` or reset SQLite file

---

## Next Steps

- [ ] Run `bash start-dev.sh`
- [ ] Test backend at http://localhost:5000
- [ ] Log into Flutter app
- [ ] View your timetable
- [ ] Try scheduling features

---

## Support

For issues:
1. Check logs in `/tmp/backend.log` and `/tmp/frontend.log`
2. Review [README.md](README.md) for detailed setup
3. Verify `.env` configuration
4. Ensure ports 5000 (backend) are available

---

**Last Updated**: 2025-01-10
