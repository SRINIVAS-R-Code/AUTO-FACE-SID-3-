@echo off
echo ============================================
echo   PostgreSQL Setup for Face Recognition
echo ============================================
echo.

echo 📋 REQUIREMENTS CHECK:
echo 1. PostgreSQL must be installed and running
echo 2. pgAdmin or psql command line tool
echo 3. Python psycopg2-binary package (already added)
echo.

echo 🔧 STEP 1: Install PostgreSQL
echo Download from: https://www.postgresql.org/download/windows/
echo - Choose version 15 or 16
echo - Install with default settings
echo - Remember the password for 'postgres' user
echo.
pause

echo 🔧 STEP 2: Start PostgreSQL Service
echo Make sure PostgreSQL service is running:
echo - Open Services (services.msc)
echo - Find "postgresql-x64-16" (or similar)
echo - Right-click → Start
echo.
pause

echo 🔧 STEP 3: Create Database and User
echo Open pgAdmin and run these SQL commands:
echo.
echo -- Create database
echo CREATE DATABASE face_recognition_db;
echo.
echo -- Create user
echo CREATE USER face_user WITH PASSWORD 'face_password_2024';
echo.
echo -- Grant permissions
echo GRANT ALL PRIVILEGES ON DATABASE face_recognition_db TO face_user;
echo ALTER USER face_user CREATEDB;
echo.
echo Or use psql command line:
echo psql -U postgres -c "CREATE DATABASE face_recognition_db;"
echo psql -U postgres -c "CREATE USER face_user WITH PASSWORD 'face_password_2024';"
echo psql -U postgres -c "GRANT ALL PRIVILEGES ON DATABASE face_recognition_db TO face_user;"
echo psql -U postgres -c "ALTER USER face_user CREATEDB;"
echo.
pause

echo 🔧 STEP 4: Switch Django to PostgreSQL
echo Updating Django settings...
cd face-recognition-dashboard\backend

REM Backup current settings
copy face_recognition_system\settings.py face_recognition_system\settings.sqlite_backup.py

REM Update database configuration
powershell -Command "(Get-Content face_recognition_system\settings.py) -replace 'django.db.backends.sqlite3', 'django.db.backends.postgresql' | Set-Content face_recognition_system\settings.py"
powershell -Command "(Get-Content face_recognition_system\settings.py) -replace 'BASE_DIR / \"db.sqlite3\"', \"'face_recognition_db'\" | Set-Content face_recognition_system\settings.py"

echo Adding PostgreSQL database config...
powershell -Command "(Get-Content face_recognition_system\settings.py) -replace 'DATABASES = \{', 'DATABASES = {`n    \"default\": {`n        \"ENGINE\": \"django.db.backends.postgresql\",`n        \"NAME\": \"face_recognition_db\",`n        \"USER\": \"face_user\",`n        \"PASSWORD\": \"face_password_2024\",`n        \"HOST\": \"localhost\",`n        \"PORT\": \"5432\",`n    }' | Set-Content face_recognition_system\settings.py"

echo.
echo 🔧 STEP 5: Test Database Connection
python -c "
import psycopg2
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
except Exception as e:
    print(f'❌ Connection failed: {e}')
    print('Please check:')
    print('1. PostgreSQL is running')
    print('2. Database and user exist')
    print('3. Credentials are correct')
    exit(1)
"

echo.
echo 🔧 STEP 6: Run Django Migrations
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
echo 🔧 STEP 7: Create Superuser
python manage.py shell -c "
from django.contrib.auth.models import User
if not User.objects.filter(username='admin').exists():
    User.objects.create_superuser('admin', 'admin@facecontrol.com', 'admin123')
    print('✅ Admin user created: admin / admin123')
else:
    print('ℹ️ Admin user already exists')
"

echo.
echo 🔧 STEP 8: Populate Sample Data
python manage.py populate_sample_data

echo.
echo ============================================
echo ✅ PostgreSQL Setup Complete!
echo ============================================
echo.
echo 🌐 Your system now uses PostgreSQL database
echo 🔄 Run the application with: python manage.py runserver
echo.
echo 📊 Database Details:
echo - Database: face_recognition_db
echo - User: face_user
echo - Host: localhost:5432
echo.
echo 🔐 Login Credentials:
echo - Admin Dashboard: admin / admin123
echo - FaceCam Control Hub: user / user123
echo.
echo 💡 To switch back to SQLite:
echo - Restore settings.sqlite_backup.py
echo - Run: python manage.py migrate
echo.
pause