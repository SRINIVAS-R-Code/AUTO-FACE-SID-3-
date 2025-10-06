# Unified Face Recognition System

A comprehensive face recognition and AI management system with role-based access control through a single server link.

## 🚀 Quick Start - Single Command

### Windows
```bash
./start-all-services.bat
```

### Linux/Mac
```bash
./start-all-services.sh
```

This single command will start both services:
- Django Backend (API Server) - `http://localhost:8000`
- Unified Frontend (FaceCam Control Hub) - `http://localhost:8081`

## 🎯 Access the System

**Main Login Portal**: http://localhost:8081

Users login here and get automatically redirected based on their role:
- **Admin users** → Face Recognition Dashboard (http://localhost:8082)
- **Regular users** → FaceCam Control Hub (http://localhost:8081)

## 👥 User Accounts

### Regular User (FaceCam Control Hub)
- **Username**: `user`
- **Password**: `user123`
- **Dashboard**: FaceCam Control Hub with AI face detection features

### Admin User (Admin Dashboard)
- **Username**: `admin`
- **Password**: `admin123`
- **Dashboard**: Enterprise Admin Dashboard with attendance management

## 🏗️ System Architecture

```
Main Login Portal (http://localhost:8081)
    ↓
Role-based Authentication
    ↓
Django API (http://localhost:8000)
    ↓
Automatic Redirection:
├── Admin Users → Face Recognition Dashboard (http://localhost:8082)
│   ├── Employee Management
│   ├── Attendance Tracking
│   ├── System Analytics
│   ├── Camera Management
│   └── Face Detection Logs
│
└── Regular Users → FaceCam Control Hub (http://localhost:8081)
    ├── Real-time Face Detection
    ├── Camera Controls & Recording
    ├── Sentiment Analysis
    ├── AI Chat Assistant
    └── Break Suggestions
```

## 🔧 Manual Startup (Alternative)

If you prefer to start services individually:

### 1. Start Django Backend
```bash
cd face-recognition-dashboard/backend
python manage.py runserver
```

### 2. Start Unified Frontend
```bash
cd "face control hub"
npm run dev
```

## 📋 Prerequisites

- Python 3.9+
- Node.js 18+
- npm or yarn

## 🔐 Authentication Flow

1. User logs in through FaceCam Control Hub login page
2. Credentials are verified against Django backend
3. Based on user role (staff/superuser), automatic redirection occurs:
   - **Admin**: Redirected to Face Recognition Dashboard
   - **User**: Remains in FaceCam Control Hub

## 🎨 Features

### FaceCam Control Hub (Regular Users)
- ✅ Real-time face detection with 68-point landmarks
- ✅ Camera management and recording
- ✅ Sentiment analysis and emotion detection
- ✅ AI-powered break suggestions
- ✅ Live camera feed with overlays
- ✅ Snapshot capture functionality

### Face Recognition Dashboard (Admin Users)
- ✅ Employee database management
- ✅ Automated attendance tracking
- ✅ Face recognition with confidence scoring
- ✅ System health monitoring
- ✅ Analytics and reporting
- ✅ Camera feed management

## 🛠️ Development

### Project Structure
```
├── face control hub/          # React app for regular users
├── face-recognition-dashboard/
│   ├── backend/               # Django REST API
│   └── frontend/              # React admin dashboard
├── start-all-services.bat     # Windows startup script
├── start-all-services.sh      # Linux/Mac startup script
└── UNIFIED_SYSTEM_README.md   # This file
```

### API Endpoints
- `POST /api/auth/login/` - User authentication
- `POST /api/auth/logout/` - User logout
- `GET /api/auth/user/` - Current user info
- `GET /api/dashboard/stats/` - Dashboard statistics
- `POST /api/face-recognition/recognize/` - Face recognition

## 🚨 Troubleshooting

### Port Conflicts
If ports 8000, 8081, or 8082 are in use, the scripts will automatically find available ports.

### Services Not Starting
1. Ensure all dependencies are installed
2. Check that Python and Node.js are properly installed
3. Verify no other services are using the required ports

### Authentication Issues
- Django backend must be running for authentication to work
- Check browser console for CORS or network errors

## 📞 Support

For issues or questions:
1. Check the terminal output for error messages
2. Verify all services are running on their expected ports
3. Ensure database migrations have been applied (`python manage.py migrate`)

---

**🎉 Enjoy your unified face recognition system!**