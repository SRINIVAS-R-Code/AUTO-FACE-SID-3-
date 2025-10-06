#!/bin/bash

echo "🚀 Starting Unified Face Recognition System..."
echo

echo "🔧 Starting Django Backend (API Server)..."
cd "face-recognition-dashboard/backend" && python manage.py runserver 127.0.0.1:8000 &
BACKEND_PID=$!

sleep 3

echo "📊 Starting Face Recognition Dashboard Frontend..."
cd "../../face-recognition-dashboard/frontend" && npm run dev &
DASHBOARD_PID=$!

sleep 3

echo "💻 Starting FaceCam Control Hub (Login Portal)..."
cd "../../face control hub" && npm run dev &
HUB_PID=$!

echo
echo "⚡ All services are starting up..."
echo
echo "🌐 Main Login Portal: http://localhost:8081"
echo
echo "👥 Login Credentials:"
echo "  Regular User (FaceCam Control Hub): username: user, password: user123"
echo "  Admin User (Face Recognition Dashboard): username: admin, password: admin123"
echo
echo "📋 Features:"
echo "  - Unified login portal with role-based redirection"
echo "  - FaceCam Control Hub: AI face detection and camera controls"
echo "  - Face Recognition Dashboard: Attendance management and analytics"
echo "  - Django Backend: API services for both frontends"
echo
echo "Services are running in background. Press Ctrl+C to stop all services."

# Wait for user interrupt
trap "echo '🛑 Stopping all services...'; kill $BACKEND_PID $DASHBOARD_PID $HUB_PID; exit" INT
wait