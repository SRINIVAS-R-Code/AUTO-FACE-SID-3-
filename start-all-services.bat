@echo off
echo Starting Unified Face Recognition System...
echo.

echo Starting Django Backend (API Server)...
start "Django Backend" cmd /k "cd face-recognition-dashboard\backend && python manage.py runserver 127.0.0.1:8000"

timeout /t 3 /nobreak > nul

echo Starting Face Recognition Dashboard Frontend...
start "Face Recognition Dashboard" cmd /k "cd face-recognition-dashboard\frontend && npm run dev"

timeout /t 3 /nobreak > nul

echo Starting FaceCam Control Hub (Login Portal)...
start "FaceCam Control Hub" cmd /k "cd face control hub && npm run dev"

echo.
echo All services are starting up...
echo.
echo 🌐 Main Login Portal: http://localhost:8081
echo.
echo 👥 Login Credentials:
echo   Regular User (FaceCam Control Hub): username: user, password: user123
echo   Admin User (Face Recognition Dashboard): username: admin, password: admin123
echo.
echo 📋 Features:
echo   - Unified login portal with role-based redirection
echo   - FaceCam Control Hub: AI face detection and camera controls
echo   - Face Recognition Dashboard: Attendance management and analytics
echo   - Django Backend: API services for both frontends
echo.
echo Press any key to exit this window (services will continue running in background)...
pause > nul