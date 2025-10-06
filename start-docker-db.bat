@echo off
echo ============================================
echo   Docker PostgreSQL Setup for Face Recognition
echo ============================================
echo.

echo 📋 REQUIREMENTS CHECK:
echo 1. Docker Desktop must be installed and running
echo 2. Docker Compose must be available
echo 3. Ports 5432 and 5050 must be available
echo.

echo 🔧 STEP 1: Start PostgreSQL with Docker
echo Starting PostgreSQL database and pgAdmin...
docker-compose up -d

echo.
echo ⏳ Waiting for PostgreSQL to be ready...
timeout /t 10 /nobreak > nul

echo.
echo 🔧 STEP 2: Test Database Connection
cd face-recognition-dashboard\backend
python -c "
import psycopg2
import time
max_attempts = 10
for attempt in range(max_attempts):
    try:
        conn = psycopg2.connect(
            dbname='face_recognition_db',
            user='face_user',
            password='face_password_2024',
            host='localhost',
            port='5432'
        )
        print('✅ PostgreSQL connection successful!')
        conn.close()
        break
    except Exception as e:
        if attempt < max_attempts - 1:
            print(f'⏳ Attempt {attempt + 1}/{max_attempts}: Waiting for database...')
            time.sleep(3)
        else:
            print(f'❌ Connection failed after {max_attempts} attempts: {e}')
            print('Please check:')
            print('1. Docker is running')
            print('2. Containers are started (docker ps)')
            print('3. No firewall blocking port 5432')
            exit(1)
"

echo.
echo 🔧 STEP 3: Run Django Migrations
python manage.py makemigrations
if %errorlevel% neq 0 (
    echo ❌ Makemigrations failed
    pause
    exit /b 1
)

python manage.py migrate
if %errorlevel% neq 0 (
    echo ❌ Migration failed
    pause
    exit /b 1
)

echo.
echo 🔧 STEP 4: Create Admin User
python manage.py shell -c "
from django.contrib.auth.models import User
if not User.objects.filter(username='admin').exists():
    User.objects.create_superuser('admin', 'admin@facecontrol.com', 'admin123')
    print('✅ Admin user created: admin / admin123')
else:
    print('ℹ️ Admin user already exists')
"

echo.
echo 🔧 STEP 5: Populate Sample Data
python manage.py populate_sample_data

echo.
echo ============================================
echo ✅ Docker PostgreSQL Setup Complete!
echo ============================================
echo.
echo 🌐 Services Running:
echo   • PostgreSQL Database: localhost:5432
echo   • pgAdmin Web Interface: http://localhost:5050
echo.
echo 🔐 Database Credentials:
echo   • Database: face_recognition_db
echo   • User: face_user
echo   • Password: face_password_2024
echo.
echo 🔐 pgAdmin Login:
echo   • Email: admin@facecontrol.com
echo   • Password: admin123
echo.
echo 🚀 Django Application:
echo   • Backend API: http://127.0.0.1:8000
echo   • FaceCam Control Hub: http://localhost:8081
echo   • Admin Dashboard: http://localhost:8082
echo.
echo 📋 Useful Docker Commands:
echo   • View running containers: docker ps
echo   • View logs: docker-compose logs
echo   • Stop services: docker-compose down
echo   • Restart: docker-compose restart
echo.
echo 🎯 Ready to use! Your face recognition system is now running with PostgreSQL in Docker.
echo.
pause